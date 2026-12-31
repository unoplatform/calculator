#!/bin/bash
set -euo pipefail

# Builds the universal (arm64 and x64) macOS package for the Mac App Store.
# Usage: build-pkg.sh <provisioning profile> <output directory>
# The "Apple Distribution" and "3rd Party Mac Developer Installer" (or "Mac Installer Distribution")
# certificates must be in the keychain.

PROFILE=$1
OUTPUT=$2

ROOT=$(cd "$(dirname "$0")/../.." && pwd)
PROJECT=$ROOT/src/Calculator/Calculator.csproj
WORK=$(mktemp -d)
FRAMEWORK=net11.0-desktop

# Identity and expiration of the profile
security cms -D -i "$PROFILE" -o "$WORK/profile.plist"
echo "Profile: $(plutil -extract Name raw "$WORK/profile.plist"), platforms: $(plutil -extract Platform json -o - "$WORK/profile.plist"), expires: $(plutil -extract ExpirationDate raw "$WORK/profile.plist")"
TEAM_ID=$(plutil -extract TeamIdentifier.0 raw "$WORK/profile.plist")
BUNDLE_ID=$(sed -n 's:.*<ApplicationId>\(.*\)</ApplicationId>.*:\1:p' "$PROJECT")

# The App Store requires the sandbox, and the identifiers of the profile
cp "$ROOT/build/macos/Entitlements.plist" "$WORK/Entitlements.plist"
/usr/libexec/PlistBuddy \
	-c "Add :com.apple.application-identifier string $TEAM_ID.$BUNDLE_ID" \
	-c "Add :com.apple.developer.team-identifier string $TEAM_ID" \
	"$WORK/Entitlements.plist"

identity() {
	security find-identity -v $2 | grep -E "$1" | head -1 | sed -E 's/^ *[0-9]+\) ([0-9A-F]+) .*/\1/'
}

APP_IDENTITY=$(identity "Apple Distribution|3rd Party Mac Developer Application" "-p codesigning")
INSTALLER_IDENTITY=$(identity "Mac Developer Installer|Mac Installer Distribution" "-p basic")

property() {
	dotnet msbuild "$PROJECT" -p:TargetFramework=$FRAMEWORK -p:Configuration=Release -getProperty:$1
}

for ARCH in arm64 x64; do
	dotnet publish "$PROJECT" -f $FRAMEWORK -r osx-$ARCH -c Release \
		"-p:InformationalVersion=${GITVERSION_INFORMATIONALVERSION:-1.0.0}" \
		-o "$WORK/$ARCH"
done

# The app bundle is created here, as the PackageFormat property of the Uno SDK does not support native AOT
APP="$WORK/Uno Calculator.app"
RESOURCES=$APP/Contents/Resources
mkdir -p "$APP/Contents/MacOS" "$RESOURCES"
ditto "$WORK/arm64" "$RESOURCES"
rm -rf "$RESOURCES"/*.dSYM "$RESOURCES/Calculator"
lipo -create "$WORK/arm64/Calculator" "$WORK/x64/Calculator" -output "$APP/Contents/MacOS/Calculator"

# The libraries of the packages are already universal
for LIBRARY in "$RESOURCES"/*.dylib; do
	NAME=$(basename "$LIBRARY")
	if [ "$(lipo -archs "$LIBRARY" | wc -w)" -eq 1 ]; then
		lipo -create "$WORK/arm64/$NAME" "$WORK/x64/$NAME" -output "$LIBRARY"
	fi
	lipo "$LIBRARY" -verify_arch arm64 x86_64
done

ICONS=$WORK/icon.iconset
mkdir -p "$ICONS"
for SIZE in 16 32 128 256 512; do
	sips -z $SIZE $SIZE "$ROOT/src/Calculator/Assets/Icons/icon.png" --out "$ICONS/icon_${SIZE}x$SIZE.png" > /dev/null
	sips -z $((SIZE * 2)) $((SIZE * 2)) "$ROOT/src/Calculator/Assets/Icons/icon.png" --out "$ICONS/icon_${SIZE}x$SIZE@2x.png" > /dev/null
done
iconutil -c icns "$ICONS" -o "$RESOURCES/icon.icns"

PLIST=$APP/Contents/Info.plist
cp "$ROOT/build/macos/Info.plist" "$PLIST"
plutil -replace CFBundleIdentifier -string "$BUNDLE_ID" "$PLIST"
plutil -replace CFBundleShortVersionString -string "$(property ApplicationDisplayVersion)" "$PLIST"
plutil -replace CFBundleVersion -string "$(property ApplicationVersion)" "$PLIST"
plutil -lint "$PLIST"
plutil -p "$PLIST"

# Check that the application starts, before it is signed for the store: it can only be started by the store after that
"$APP/Contents/MacOS/Calculator" > "$WORK/run.log" 2>&1 &
APP_PID=$!
sleep 15
screencapture -x "${SCREENSHOT_PATH:-$WORK/screenshot.png}" || true
if ! kill "$APP_PID"; then
	cat "$WORK/run.log"
	echo "The application does not start"
	exit 1
fi
cat "$WORK/run.log"

cp "$PROFILE" "$APP/Contents/embedded.provisionprofile"
xattr -cr "$APP"

# The libraries are signed first, then the application
find "$APP/Contents" -name '*.dylib' -print0 | xargs -0 codesign --force --timestamp --sign "$APP_IDENTITY"
codesign --force --timestamp --options runtime --entitlements "$WORK/Entitlements.plist" --sign "$APP_IDENTITY" "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"

mkdir -p "$OUTPUT"
productbuild --component "$APP" /Applications --sign "$INSTALLER_IDENTITY" "$OUTPUT/Uno-Calculator.pkg"
pkgutil --check-signature "$OUTPUT/Uno-Calculator.pkg"

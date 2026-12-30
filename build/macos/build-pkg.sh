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

for ARCH in arm64 x64; do
	dotnet publish "$PROJECT" -f $FRAMEWORK -r osx-$ARCH -c Release \
		-p:PackageFormat=app \
		-p:UnoMacOSMinimumSystemVersion=12.0 \
		-p:UnoMacOSCustomInfoPlist="$ROOT/build/macos/Info.plist" \
		"-p:InformationalVersion=${GITVERSION_INFORMATIONALVERSION:-1.0.0}" \
		-o "$WORK/$ARCH"
done

APP=$WORK/universal/Calculator.app
mkdir -p "$WORK/universal"

dotnet msbuild "$PROJECT" -t:UnoMergeBundles -p:TargetFramework=$FRAMEWORK \
	-p:UnoX64Bundle="$(find "$WORK/x64" -maxdepth 1 -name '*.app')" \
	-p:UnoArm64Bundle="$(find "$WORK/arm64" -maxdepth 1 -name '*.app')" \
	-p:UnoFatBundle="$APP"

lipo -info "$APP/Contents/MacOS/Calculator"
cp "$PROFILE" "$APP/Contents/embedded.provisionprofile"
xattr -cr "$APP"

# The libraries are signed first, then the application
find "$APP/Contents" -name '*.dylib' -print0 | xargs -0 codesign --force --timestamp --sign "$APP_IDENTITY"
codesign --force --timestamp --options runtime --entitlements "$WORK/Entitlements.plist" --sign "$APP_IDENTITY" "$APP"
codesign --verify --deep --strict --verbose=2 "$APP"

mkdir -p "$OUTPUT"
productbuild --component "$APP" /Applications --sign "$INSTALLER_IDENTITY" "$OUTPUT/Uno-Calculator.pkg"
pkgutil --check-signature "$OUTPUT/Uno-Calculator.pkg"

#!/usr/bin/env bash
# Sets ApplePackagePath, AppleVersion and AppleBuildNumber from the one .ipa or .pkg in a folder.
set -euo pipefail

packages="$(find "$1" -type f \( -name '*.ipa' -o -name '*.pkg' \))"
if [[ -z "$packages" || "$packages" == *$'\n'* ]]; then
  echo "##vso[task.logissue type=error]Expected one .ipa or .pkg in $1, found: ${packages:-none}"
  exit 1
fi

work="$(mktemp -d)"
if [[ "$packages" == *.ipa ]]; then
  unzip -q "$packages" 'Payload/*.app/Info.plist' -d "$work"
  plist="$(find "$work/Payload" -mindepth 2 -maxdepth 2 -name Info.plist)"
else
  pkgutil --expand-full "$packages" "$work/pkg"
  plist="$(find "$work/pkg" -path '*.app/Contents/Info.plist' -not -path '*.app/*.app/*')"
fi

version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$plist")"
build="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$plist")"
echo "$packages: version $version, build $build"
echo "##vso[task.setvariable variable=ApplePackagePath]$packages"
echo "##vso[task.setvariable variable=AppleVersion]$version"
echo "##vso[task.setvariable variable=AppleBuildNumber]$build"

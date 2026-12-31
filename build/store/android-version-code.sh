#!/usr/bin/env bash
# Sets the AndroidVersionCode pipeline variable from an .aab file.
set -euo pipefail

tool="$(mktemp -d)/bundletool.jar"
curl -fsSL --retry 3 -o "$tool" https://github.com/google/bundletool/releases/download/1.18.3/bundletool-all-1.18.3.jar
echo "a099cfa1543f55593bc2ed16a70a7c67fe54b1747bb7301f37fdfd6d91028e29  $tool" | sha256sum -c -

code="$(java -jar "$tool" dump manifest --bundle "$1" --xpath /manifest/@android:versionCode)"
[[ "$code" =~ ^[0-9]+$ ]] || { echo "##vso[task.logissue type=error]Unexpected version code: $code"; exit 1; }
echo "Version code: $code"
echo "##vso[task.setvariable variable=AndroidVersionCode]$code"

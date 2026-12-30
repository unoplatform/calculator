#!/bin/bash
set -e

# Builds the calculation engine for Android.
# ANDROID_NDK_HOME must be the path of the Android NDK, version 28 or later:
# Android 15 devices can require native libraries to be aligned on 16 KB pages, which is the default from this version.

NDK=${ANDROID_NDK_HOME:-$ANDROID_NDK_LATEST_HOME}

if [ -z "$NDK" ]; then
	echo "ANDROID_NDK_HOME must be set to the path of the Android NDK" >&2
	exit 1
fi

TOOLCHAIN=$(echo "$NDK"/toolchains/llvm/prebuilt/*/bin)

# The minimum Android version supported by .NET 11
API_LEVEL=24

buildManager() {
	OUTPUT_PATH=bin/android/$2
	mkdir -p $OUTPUT_PATH

	echo "Building CalcManager for $2 - $OUTPUT_PATH"

	"$TOOLCHAIN/clang++" \
		--target=$1$API_LEVEL \
		-std=c++17 \
		-O2 \
		-fPIC \
		-shared \
		-static-libstdc++ \
		-Wl,-soname,libCalcManager.so \
		-Wl,-z,max-page-size=16384 \
		-Wl,--strip-debug \
		-o $OUTPUT_PATH/libCalcManager.so \
		CEngine/*.cpp Ratpack/*.cpp *.cpp -I.
}

buildManager "armv7a-linux-androideabi" "armeabi-v7a" &
ARM=$!
buildManager "aarch64-linux-android" "arm64-v8a" &
ARM64=$!
buildManager "x86_64-linux-android" "x86_64" &
X64=$!

wait $ARM
wait $ARM64
wait $X64

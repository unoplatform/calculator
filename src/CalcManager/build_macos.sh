#!/bin/bash
set -e

# Builds the calculation engine for macOS.

buildManager() {
	OUTPUT_PATH=bin/runtimes/osx-$2/native
	mkdir -p $OUTPUT_PATH

	echo "Building CalcManager for $2 - $OUTPUT_PATH"

	xcrun -sdk macosx clang++ \
		-target $1-apple-macos14.0 \
		-std=c++1z \
		-stdlib=libc++ \
		-O2 \
		-dynamiclib \
		-install_name @rpath/libCalcManager.dylib \
		-o $OUTPUT_PATH/libCalcManager.dylib \
		CEngine/*.cpp Ratpack/*.cpp *.cpp -I.
}

buildManager x86_64 x64
buildManager arm64 arm64

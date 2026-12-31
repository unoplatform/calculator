#!/bin/bash
set -e

# Builds the calculation engine for Linux.
# The arm and arm64 versions need the packages g++-arm-linux-gnueabihf and g++-aarch64-linux-gnu.

buildManager() {
	CALCMANAGER_PATH=bin/runtimes/linux-$2/native
	mkdir -p $CALCMANAGER_PATH

	echo "Building CalcManager for $2 - $CALCMANAGER_PATH"

	# cstdint is no longer included by the other standard headers since GCC 13
	$1 \
		-std=c++1z \
		-O2 \
		-include cstdint \
		-D__LINUX__=1 \
		-fPIC \
		-shared \
		-static-libstdc++ \
		-static-libgcc \
		-o $CALCMANAGER_PATH/libCalcManager.so \
		CEngine/*.cpp Ratpack/*.cpp *.cpp -I.
}

buildManager "g++" "x64" &
X64=$!
buildManager "arm-linux-gnueabihf-g++" "arm" &
ARM=$!
buildManager "aarch64-linux-gnu-g++" "arm64" &
ARM64=$!

wait $X64
wait $ARM
wait $ARM64

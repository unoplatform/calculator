#!/bin/bash
set -e

# Builds the calculation engine as static libraries for iOS devices and simulators.

buildManager() {
	SDK=$1
	TARGET=$2
	OUTPUT_PATH=$PWD/$3
	OBJ_PATH=$PWD/obj/$3
	SOURCES=$(ls $PWD/CEngine/*.cpp $PWD/Ratpack/*.cpp $PWD/*.cpp)
	INCLUDE_PATH=$PWD

	echo "Building CalcManager for $TARGET - $OUTPUT_PATH"

	mkdir -p $OUTPUT_PATH $OBJ_PATH

	(cd $OBJ_PATH && rm -f *.o && xcrun -sdk $SDK clang++ \
		-target $TARGET \
		-std=c++1z \
		-stdlib=libc++ \
		-O2 \
		-c \
		$SOURCES -I$INCLUDE_PATH)

	xcrun -sdk $SDK libtool -static $OBJ_PATH/*.o -o $OUTPUT_PATH/libCalcManager.a
}

buildManager iphoneos arm64-apple-ios15.0 bin/ios/arm64
buildManager iphonesimulator arm64-apple-ios15.0-simulator bin/iossimulator/arm64
buildManager iphonesimulator x86_64-apple-ios15.0-simulator bin/iossimulator/x64

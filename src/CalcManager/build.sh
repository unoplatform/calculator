#!/bin/bash
set -e

# Builds the calculation engine for WebAssembly.
#
# The Emscripten version must match the one used by the .NET WebAssembly workload. It is part of the
# names of the "Microsoft.NET.Runtime.Emscripten.*" packs installed by `dotnet workload install wasm-tools`.
#
# To run this script locally:
# - if cloned from windows, ensure that line endings are `LF`
# - under linux: cd to your_path/calculator/src/CalcManager
# - under WSL: cd `wslpath "your_path\calculator\src\CalcManager"`
# Execute the following:
#   git clone --branch 6.0.2 https://github.com/emscripten-core/emsdk
#   cd emsdk
#   ./emsdk install 6.0.2
#   ./emsdk activate 6.0.2
#   source ./emsdk_env.sh
# Navigate back to this file's folder in the same terminal

EMSCRIPTEN_VERSION=6.0.2

if ! emcc --version | grep -q " $EMSCRIPTEN_VERSION "; then
	echo "Emscripten $EMSCRIPTEN_VERSION must be active" >&2
	exit 1
fi

# Uno.Wasm.Bootstrap selects the library with the features given by the folder names
OUTPUT_PATH=bin/wasm/CalcManager.a/$EMSCRIPTEN_VERSION/st,simd
OBJ_PATH=obj/wasm

rm -rf $OBJ_PATH
mkdir -p $OUTPUT_PATH $OBJ_PATH

echo "Building CalcManager for WebAssembly"

for file in CEngine/*.cpp Ratpack/*.cpp *.cpp; do
	echo "$file"
done | xargs -P "$(nproc)" -I {} sh -c '
	emcc -std=c++17 -O2 -msimd128 -fwasm-exceptions -sWASM_LEGACY_EXCEPTIONS=0 -I. \
		-c "$1" -o "$2/$(echo "$1" | tr / _).o"' _ {} $OBJ_PATH

rm -f $OUTPUT_PATH/CalcManager.a
emar rcs $OUTPUT_PATH/CalcManager.a $OBJ_PATH/*.o

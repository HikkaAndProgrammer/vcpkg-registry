#!/usr/bin/env bash
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/../.." && pwd)"
gcc_root="${GCC_ROOT:-/opt/gcc-16.2}"

export VCPKG_ROOT="${VCPKG_ROOT:-$HOME/vcpkg}"
export VCPKG_APP_C_COMPILER="${VCPKG_APP_C_COMPILER:-$gcc_root/bin/gcc-16.2}"
export VCPKG_APP_CXX_COMPILER="${VCPKG_APP_CXX_COMPILER:-$gcc_root/bin/g++-16.2}"

cmake -S "$here" -B "$here/build" -G Ninja \
    -DCMAKE_TOOLCHAIN_FILE="$VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake" \
    -DVCPKG_OVERLAY_PORTS="$root/ports" \
    -DVCPKG_OVERLAY_TRIPLETS="$root/triplets" \
    -DVCPKG_TARGET_TRIPLET=x64-linux-app \
    -DVCPKG_HOST_TRIPLET=x64-linux-app \
    -DCMAKE_CXX_COMPILER="$VCPKG_APP_CXX_COMPILER" \
    -DCMAKE_CXX_STANDARD=26 \
    -DCMAKE_EXE_LINKER_FLAGS="-Wl,-rpath,$(dirname "$("$VCPKG_APP_CXX_COMPILER" -print-file-name=libstdc++.so)")"
cmake --build "$here/build"
"$here/build/test_erslib"
echo "OK"

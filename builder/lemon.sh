#!/usr/bin/env bash
# lemon 1.3.1 — OpenROAD gpl/dpl/stt/cts 的圖演算法庫(header + libliblemon.a)
# find_package(LEMON NAMES LEMON lemon) 找其 LEMONConfig.cmake
set -e
src="$(prepare_src lemon)"
# BCR(coin-or-lemon 1.3.1.bcr.1)的官方修補:demo includes、macOS libc++
# allocator 問題(與 OpenROAD Bazel 建置同一組 patch)
patch -d "$src" -p1 < "$PATCHES_DIR/lemon/lemon.patch"
patch -d "$src" -p1 < "$PATCHES_DIR/lemon/allocator-patch.patch"
# cmake 4 移除 CMP0048 OLD 行為(lemon 的 project() 無 VERSION,NEW 行為等價)
patch -d "$src" -p1 < "$PATCHES_DIR/lemon/cmake4-compat.patch"
cmake_old_ok -B build -S "$src" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/lemon" \
    -DBUILD_SHARED_LIBS=OFF \
    -DLEMON_ENABLE_GLPK=OFF -DLEMON_ENABLE_COIN=OFF -DLEMON_ENABLE_ILOG=OFF \
    -DLEMON_BUILD_EXAMPLES=OFF -DLEMON_BUILD_TESTS=OFF -DLEMON_BUILD_TOOLS=OFF -DLEMON_BUILD_DOC=OFF
cmake --build build -j"$NPROC" >/dev/null
cmake --install build >/dev/null

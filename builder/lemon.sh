#!/usr/bin/env bash
# lemon 1.3.1 — OpenROAD gpl/dpl/stt/cts 的圖演算法庫(header + libliblemon.a)
# find_package(LEMON NAMES LEMON lemon) 找其 LEMONConfig.cmake
set -e
src="$(prepare_src lemon)"
# patch 系列:patches/lemon/NNNN-*.patch 依檔名字典序套用(慣例見 patches/README.md)
# 0001-0002 = BCR 官方修補(demo includes、macOS libc++ allocator;與 OpenROAD
# Bazel 建置同一組 patch);0003 = cmake4 移除 CMP0048 OLD 行為(project() 無
# VERSION,NEW 行為等價)
for p in "$PATCHES_DIR"/lemon/*.patch; do patch -d "$src" -p1 < "$p"; done
cmake_old_ok -B build -S "$src" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/lemon" \
    -DBUILD_SHARED_LIBS=OFF \
    -DLEMON_ENABLE_GLPK=OFF -DLEMON_ENABLE_COIN=OFF -DLEMON_ENABLE_ILOG=OFF \
    -DLEMON_BUILD_EXAMPLES=OFF -DLEMON_BUILD_TESTS=OFF -DLEMON_BUILD_TOOLS=OFF -DLEMON_BUILD_DOC=OFF
cmake --build build -j"$NPROC" >/dev/null
cmake --install build >/dev/null

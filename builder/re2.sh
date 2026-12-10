#!/usr/bin/env bash
# re2 2024-07-02 — or-tools 的 regex 引擎,靜態庫 + re2Config.cmake
set -e
cmake -B build -S "$(prepare_src re2)" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/re2" \
    -DCMAKE_PREFIX_PATH="$LIBS_ROOT/abseil" \
    -DBUILD_SHARED_LIBS=OFF \
    -DRE2_BUILD_TESTING=OFF
cmake --build build -j"$NPROC"
cmake --install build >/dev/null

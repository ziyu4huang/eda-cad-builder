#!/usr/bin/env bash
# spdlog 1.15 — OpenROAD 的日誌庫(header-only,附 bundled fmt)
set -e
cmake -B build -S "$(prepare_src spdlog)" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/spdlog" \
    -DSPDLOG_BUILD_EXAMPLES=OFF -DSPDLOG_BUILD_TESTS=OFF \
    -DSPDLOG_BUILD_BENCH=OFF -DSPDLOG_INSTALL=ON
cmake --build build -j"$NPROC" >/dev/null
cmake --install build >/dev/null

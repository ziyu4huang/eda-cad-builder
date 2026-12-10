#!/usr/bin/env bash
# eigen3 — header-only → _libs/eigen(提供 Eigen3Config.cmake 給 nextpnr find_package)
set -e
cmake_old_ok -B build -S "$(prepare_src eigen)" \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/eigen" \
    -DBUILD_TESTING=OFF \
    -DEIGEN_BUILD_DOC=OFF
cmake --install build

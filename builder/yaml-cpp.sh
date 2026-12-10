#!/usr/bin/env bash
# yaml-cpp 0.8 — OpenROAD odb/3dblox 的 YAML 讀寫(靜態庫 + yaml-cppConfig.cmake)
set -e
cmake_old_ok -B build -S "$(prepare_src yaml-cpp)" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/yaml-cpp" \
    -DYAML_CPP_BUILD_TESTS=OFF \
    -DYAML_CPP_BUILD_TOOLS=OFF \
    -DYAML_CPP_BUILD_CONTRIB=OFF \
    -DYAML_BUILD_SHARED_LIBS=OFF \
    -DYAML_CPP_FORMAT_DOC=OFF
cmake --build build -j"$NPROC"
cmake --install build >/dev/null

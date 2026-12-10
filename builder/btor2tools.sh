#!/usr/bin/env bash
# btor2tools — Btor2 前後端(boolector 的 parser;靜態庫 + btorsim/catbtor 工具)
set -e
cd "$(prepare_src btor2tools)"

cmake -B build -S . \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/btor2tools" \
    -DBUILD_SHARED_LIBS=OFF \
    -DBUILD_BTOR2AIGER=OFF \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build build -j"$NPROC"
cmake --install build

step "btor2tools: $(ls "$LIBS_ROOT/btor2tools/lib" 2>/dev/null | tr '\n' ' ')"

#!/usr/bin/env bash
# icestorm-bba — 用 nextpnr 的 export 模式從 icestorm chipdb txt 產生 .bba 檔
# (chipdb.py 需要建置機的 python3 — 這是建置期依賴,非套件依賴)
set -e
cmake -B export -S "$(prepare_src nextpnr)" \
    -DCMAKE_BUILD_TYPE=Release \
    -DARCH=ice40 \
    -DBUILD_GUI=OFF -DBUILD_PYTHON=OFF -DUSE_IPO=OFF \
    -DPython3_EXECUTABLE="$STAGE_ROOT/bin/python3" \
    -DICEBOX_DATADIR="$LIBS_ROOT/icestorm/share/icebox" \
    -DEXPORT_BBA_FILES="$BUILD_DIR/bba-files" \
    -DCMAKE_PREFIX_PATH="$LIBS_ROOT/boost;$LIBS_ROOT/eigen" \
    -DBoost_USE_STATIC_LIBS=ON
cmake --build export -j"$NPROC" --target nextpnr-all-bba

step "bba files:"
ls -la "$BUILD_DIR/bba-files/ice40/" || true

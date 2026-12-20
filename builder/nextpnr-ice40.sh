#!/usr/bin/env bash
# nextpnr-ice40 — import icestorm-bba 的 .bba,bbasm 由本樹自動編(native build)
# BUILD_PYTHON=OFF(MVP 捨 python 整合);chipdb 以 embed 模式編進 binary(可搬遷)
set -e
# -L vendored zlib:boost_iostreams 的 link 介面帶裸 -lz(Linux 無系統 libz 時
# ld 解不到 — v2 精簡映像移除 zlib1g-dev 後現形);zlib 本就設計為靜態連結
cmake -B build -S "$(prepare_src nextpnr)" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/ \
    -DARCH=ice40 \
    -DBUILD_GUI=OFF -DBUILD_PYTHON=OFF -DUSE_IPO=OFF \
    -DPython3_EXECUTABLE="$STAGE_ROOT/bin/python3" \
    -DIMPORT_BBA_FILES="$BUILDS_ROOT/icestorm-bba/bba-files" \
    -DCMAKE_PREFIX_PATH="$LIBS_ROOT/boost;$LIBS_ROOT/eigen" \
    -DCMAKE_EXE_LINKER_FLAGS="-L$LIBS_ROOT/zlib/lib" \
    -DBoost_USE_STATIC_LIBS=ON
cmake --build build -j"$NPROC"
DESTDIR="$OUTPUT_DIR" cmake --install build
"$STRIP" "$OUTPUT_DIR/bin/nextpnr-ice40" || true

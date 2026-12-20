#!/usr/bin/env bash
# nextpnr-ecp5 — ECP5 布局繞線(同一 nextpnr 樹的第二 arch;chipdb 內嵌 binary)
# chipdb 管線(建置期,全部用套件 python):
#   trellis_import.py(pytrellis,來自 $LIBS_ROOT/trellis/lib/trellis)
#   → chipdb-<device>.bba → bbasm → chipdb-<device>.bin(編進 binary)
set -e
export PATH="$STAGE_ROOT/bin:$PATH"

# libtrellis.so 帶 zlib 依賴,裸 Linux 無系統 libz → 補 vendored -L
cmake -B build -S "$(prepare_src nextpnr)" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/ \
    -DARCH=ecp5 \
    -DBUILD_GUI=OFF -DBUILD_PYTHON=OFF -DUSE_IPO=OFF \
    -DTRELLIS_INSTALL_PREFIX="$LIBS_ROOT/trellis" \
    -DPython3_EXECUTABLE="$STAGE_ROOT/bin/python3" \
    -DCMAKE_PREFIX_PATH="$LIBS_ROOT/boost;$LIBS_ROOT/eigen" \
    -DCMAKE_EXE_LINKER_FLAGS="-L$LIBS_ROOT/zlib/lib" \
    -DBoost_USE_STATIC_LIBS=ON
cmake --build build -j"$NPROC"
DESTDIR="$OUTPUT_DIR" cmake --install build

"$STRIP" "$OUTPUT_DIR/bin/nextpnr-ecp5" || true
ls -la "$OUTPUT_DIR/bin/nextpnr-ecp5"

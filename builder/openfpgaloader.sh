#!/usr/bin/env bash
# openFPGALoader — FPGA 燒錄器(經 pkg-config 找 vendored libusb/libftdi/zlib)
set -e
export PKG_CONFIG_PATH="$LIBS_ROOT/zlib/lib/pkgconfig:$LIBS_ROOT/libusb/lib/pkgconfig:$LIBS_ROOT/libftdi/lib/pkgconfig"
# darwin:靜態 libusb 的 Darwin 後端需 CoreFoundation/IOKit framework
if [ "$ARCH_BASE" = "darwin" ]; then
    OFL_LINKER=(-DCMAKE_EXE_LINKER_FLAGS="-framework CoreFoundation -framework IOKit -framework Security")
else
    OFL_LINKER=()
fi
cmake -B build -S "$(prepare_src openfpgaloader)" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/ \
    -DUSE_PKGCONFIG=ON \
    -DENABLE_UDEV=OFF "${OFL_LINKER[@]}"
cmake --build build -j"$NPROC"
DESTDIR="$OUTPUT_DIR" cmake --install build

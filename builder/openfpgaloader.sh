#!/usr/bin/env bash
# openFPGALoader — FPGA 燒錄器(經 pkg-config 找 vendored libusb/libftdi/zlib)
set -e
export PKG_CONFIG_PATH="$LIBS_ROOT/zlib/lib/pkgconfig:$LIBS_ROOT/libusb/lib/pkgconfig:$LIBS_ROOT/libftdi/lib/pkgconfig"

# vendored 庫不在系統路徑:CMakeLists 的 link_directories 只覆蓋 libusb/libftdi,
# zlib(-lz)需靠 linker flags 帶 -L(Linux 無系統 zlib dev 時尤其關鍵)
LD_EXTRA="-L$LIBS_ROOT/zlib/lib -L$LIBS_ROOT/libusb/lib -L$LIBS_ROOT/libftdi/lib"
# darwin:靜態 libusb 的 Darwin 後端需 CoreFoundation/IOKit/Security framework
if [ "$ARCH_BASE" = "darwin" ]; then
    LD_EXTRA="$LD_EXTRA -framework CoreFoundation -framework IOKit -framework Security"
fi

cmake -B build -S "$(prepare_src openfpgaloader)" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/ \
    -DUSE_PKGCONFIG=ON \
    -DENABLE_UDEV=OFF \
    -DCMAKE_EXE_LINKER_FLAGS="$LD_EXTRA"
cmake --build build -j"$NPROC"
DESTDIR="$OUTPUT_DIR" cmake --install build

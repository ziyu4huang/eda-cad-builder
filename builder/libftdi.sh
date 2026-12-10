#!/usr/bin/env bash
# libftdi1 — 靜態庫 → _libs/libftdi(對 vendored 靜態 libusb)
# 只建 ftdi1-static:shared dylib 連 static libusb 需 macOS framework 旗標且我們不需要它。
# 安裝採手動 cp(headers + .a + 生成的 .pc),避免 install target 引用未建的 shared。
set -e
export PKG_CONFIG_PATH="$LIBS_ROOT/libusb/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
cmake_old_ok -B build -S "$(prepare_src libftdi)" \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/libftdi" \
    -DCMAKE_BUILD_TYPE=Release \
    -DLIBUSB_INCLUDE_DIR="$LIBS_ROOT/libusb/include/libusb-1.0" \
    -DLIBUSB_LIBRARIES="$LIBS_ROOT/libusb/lib/libusb-1.0.a" \
    -DFTDIPP=OFF -DFTDI_EEPROM=OFF \
    -DBUILD_TESTS=OFF -DEXAMPLES=OFF -DDOCUMENTATION=OFF
cmake --build build -j"$NPROC" --target ftdi1-static

install -d "$LIBS_ROOT/libftdi/lib" "$LIBS_ROOT/libftdi/include" "$LIBS_ROOT/libftdi/lib/pkgconfig"
install -m 644 build/src/libftdi1.a "$LIBS_ROOT/libftdi/lib/libftdi1.a"
for h in "$SRC_DIR"/libftdi/src/ftdi.h "$SRC_DIR"/libftdi/src/ftdi.hpp; do
    [ -f "$h" ] && install -m 644 "$h" "$LIBS_ROOT/libftdi/include/"
done
# 生成的 .pc(pkg-config 用)與版本 header
find build -name "libftdi1.pc" -exec install -m 644 {} "$LIBS_ROOT/libftdi/lib/pkgconfig/" \;
find "$SRC_DIR/libftdi/src" -maxdepth 1 -name "*.h" -exec install -m 644 {} "$LIBS_ROOT/libftdi/include/" \;

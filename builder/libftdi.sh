#!/usr/bin/env bash
# libftdi1 — 靜態庫 → _libs/libftdi(cmake;對 libusb 靜態庫)
set -e
cmake_old_ok -B build -S "$(prepare_src libftdi)" \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/libftdi" \
    -DCMAKE_BUILD_TYPE=Release \
    -DSTATICLIBS=ON -DSHAREDLIBS=OFF \
    -DLIBUSB_1_INCLUDE_DIR="$LIBS_ROOT/libusb/include/libusb-1.0" \
    -DLIBUSB_1_LIBRARY="$LIBS_ROOT/libusb/lib/libusb-1.0${SHARED_EXT/.so/.a}" \
    -DLIBUSB_1_LIBRARY_DEBUG="" \
    -DFTDIPP=OFF -DFTDI_EEPROM=OFF \
    -DBUILD_TESTS=OFF -DEXAMPLES=OFF -DDOCUMENTATION=OFF
cmake --build build -j"$NPROC"
cmake --install build

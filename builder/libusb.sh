#!/usr/bin/env bash
# libusb — 靜態庫 → _libs/libusb(release tarball 內含 configure,免 autoconf)
set -e
cd "$(prepare_src libusb)"
CFG="--prefix=$LIBS_ROOT/libusb --enable-static --disable-shared"
if [ "$ARCH_BASE" = "linux" ]; then CFG="$CFG --disable-udev"; fi
./configure $CFG
make -j"$NPROC"
make install

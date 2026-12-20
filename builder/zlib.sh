#!/usr/bin/env bash
# zlib — 靜態庫 → _libs/zlib(被 readline/boost-iostreams/nextpnr 靜態連結)
set -e
cd "$(prepare_src zlib)"
./configure --prefix="$LIBS_ROOT/zlib" --static
make -j"$NPROC"
make install

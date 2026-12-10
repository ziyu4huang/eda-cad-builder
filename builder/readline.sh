#!/usr/bin/env bash
# readline — 靜態庫 → _libs/readline(yosys 互動 shell)
set -e
cd "$(prepare_src readline)"
./configure --prefix="$LIBS_ROOT/readline" --enable-static --disable-shared
make -j"$NPROC"
make install

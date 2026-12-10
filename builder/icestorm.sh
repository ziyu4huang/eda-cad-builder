#!/usr/bin/env bash
# icestorm — ICE40 支援:icepack/iceunpack 純 C++ 工具(→ 套件 bin/)
#            + chipdb/timings 資料(→ _libs/icestorm/share/icebox,供 nextpnr bba 生成)
# 新版 icestorm 的 chipdb txt 由 python(icebox_chipdb.py)生成 — 建置期依賴 python3。
# MVP 捨棄 icebox.py python 工具群(不進套件)。
set -e
cd "$(prepare_src icestorm)"

step() { printf ' -> %s\n' "$*"; }

# chipdb txt(純資料生成,單檔幾十秒)
make -C icebox PYTHON3=python3 all

# icepack(+iceunpack symlink):純 C++,無外部依賴
make -C icepack -j"$NPROC"
install -d "$STAGE_ROOT/bin" "$LIBS_ROOT/icestorm/bin"
install -m 755 icepack/icepack "$STAGE_ROOT/bin/icepack"
install -m 755 icepack/iceunpack "$STAGE_ROOT/bin/iceunpack"

# chipdb + timings 給 nextpnr bba 生成(不進套件)
mkdir -p "$LIBS_ROOT/icestorm/share/icebox"
cp icebox/chipdb-*.txt "$LIBS_ROOT/icestorm/share/icebox/"
cp icefuzz/timings_*.txt "$LIBS_ROOT/icestorm/share/icebox/"
step "icebox data: $(ls "$LIBS_ROOT/icestorm/share/icebox" | wc -l | tr -d ' ') files"

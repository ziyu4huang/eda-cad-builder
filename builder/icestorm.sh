#!/usr/bin/env bash
# icestorm — ICE40 支援:icepack/iceunpack 等純 C++ 工具(→ 套件 bin/)
#            + chipdb 資料(→ _libs/icestorm/share/icebox,供 nextpnr bba 生成)
# MVP 捨棄 icebox.py python 工具群。
set -e
cd "$SRC_DIR/icestorm"

step() { printf ' -> %s\n' "$*"; }

# icepack(+iceunpack):純 C++,無外部依賴
make -C icepack -j"$NPROC"
install -d "$STAGE_ROOT/bin" "$LIBS_ROOT/icestorm/bin"
install -m 755 icepack/icepack "$STAGE_ROOT/bin/icepack"
[ -f icepack/iceunpack ] && install -m 755 icepack/iceunpack "$STAGE_ROOT/bin/iceunpack"

# chipdb 資料給 nextpnr bba 生成(不進套件)
mkdir -p "$LIBS_ROOT/icestorm/share/icebox"
step "chipdb files: $(ls icebox/chipdb-*.txt 2>/dev/null | wc -l | tr -d ' ')"
cp icebox/chipdb-*.txt "$LIBS_ROOT/icestorm/share/icebox/"

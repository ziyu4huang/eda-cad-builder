#!/usr/bin/env bash
# icestorm — ICE40 支援:icepack/iceunpack 純 C++ 工具(→ 套件 bin/)
#            + chipdb/timings 資料(→ _libs/icestorm/share/icebox,供 nextpnr bba 生成)
# 新版 icestorm 的 chipdb txt 由 python(icebox_chipdb.py)生成 — 建置期依賴 python3。
# icebox.py python 工具群進套件(Phase 2 起:bin/ scripts + share/icebox chipdb)。
set -e
cd "$(prepare_src icestorm)"

step() { printf ' -> %s\n' "$*"; }

# chipdb txt(純資料生成,單檔幾十秒)— 用套件 python(self-contained:離線機無 python3)
make -C icebox PYTHON3="$STAGE_ROOT/bin/python3" all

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

# ---- Phase 2:icebox.py 工具群進套件(bin scripts + share/icebox chipdb txt)----
# PREFIX=/:install 規則會把 icebox_vlog 的 /usr/local/share/icebox sed 成 /share/icebox
# (絕對路徑不可搬遷)→ 裝完再修正為「相對腳本位置」解析(bin/ 的上一層 + share/icebox)
make -C icebox install PREFIX=/ DESTDIR="$OUTPUT_DIR"
# 注意:PREFIX=/ 時 icestorm 的 install sed 會產生 `//share/icebox`(雙斜線)
sed_i 's|"[/*]*share/icebox/chipdb-%s\.txt" % ic\.device|os.path.join(os.environ.get("ICEBOX") or os.path.join(os.path.dirname(os.path.dirname(os.path.realpath(__file__)))), "share", "icebox"), "chipdb-%s.txt" % ic.device|' \
    "$OUTPUT_DIR/bin/icebox_vlog"
grep -q 'os.environ.get("ICEBOX")' "$OUTPUT_DIR/bin/icebox_vlog" || {
    echo "icebox_vlog 路徑修正失敗" >&2; exit 1
}
step "icebox 工具群: $(ls "$OUTPUT_DIR/bin" | grep -c '^icebox' | tr -d ' ') 支"

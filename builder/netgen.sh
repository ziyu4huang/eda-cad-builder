#!/usr/bin/env bash
# netgen — LVS(版圖網表 vs 原理圖網表比對);可執行檔 netgen-lvs
# - 無 GUI(--with-x=no);Tcl 直譯器接 vendored 靜態 tcl
# - sky130 等 PDK 的 LVS 以 `netgen-lvs <.spice> <spice> <tcl>` 驅動
set -e
cd "$(prepare_src netgen)"

export CPPFLAGS="-I$LIBS_ROOT/tcl/include ${CPPFLAGS:-}"
# 靜態 libtcl8.6.a 含 Tcl_Zlib*(zlib stubs)→ 需 vendored zlib
# tcltk/Makefile 的連結式是 ${LIB_SPECS_NOSTUB} ${LDFLAGS} ${LIBS}(LIBS 被 Makefile
# 自己的 `LIBS += -lm` 接管,configure 的 LIBS 進不來)→ -lz 必須走 LDFLAGS
export LDFLAGS="-L$LIBS_ROOT/zlib/lib -lz ${LDFLAGS:-}"
# darwin:static libtcl8.6.a 引用 CoreFoundation/CoreServices(與 yosys/OpenSTA 同坑)
[ "$ARCH_BASE" = "darwin" ] && export LDFLAGS="-framework CoreFoundation -framework CoreServices ${LDFLAGS:-}"

./configure --prefix=/ \
    --with-x=no \
    --with-interpreter=tcl \
    --with-tcl="$LIBS_ROOT/tcl/lib"
make -j"$NPROC"
make DESTDIR="$OUTPUT_DIR" install
# 可搬遷:與 magic 同一個 CAD_ROOT 契約(= <prefix>/lib)— wrapper、netgenexec.c、
# netgen.tcl 三處都以 $CAD_ROOT/netgen/{tcl,python} 尋址,否則退回編譯期絕對路徑
# (prefix=/ → 無效)。wrapper 未設 CAD_ROOT 時以自身位置補上
sed_i 's|^tcl_dir_resolved=//lib/netgen/tcl$|CAD_ROOT="${CAD_ROOT:-$(cd "$(dirname "$0")/../lib" \&\& pwd)}"; export CAD_ROOT\ntcl_dir_resolved=$CAD_ROOT/netgen/tcl|' \
    "$OUTPUT_DIR/bin/netgen"
sed_i 's|^py_dir_resolved=//lib/netgen/python$|py_dir_resolved=$CAD_ROOT/netgen/python|' \
    "$OUTPUT_DIR/bin/netgen"
grep -q 'CAD_ROOT:-' "$OUTPUT_DIR/bin/netgen" \
    || { echo "netgen: wrapper 的 CAD_ROOT 修法未命中(上游格式變了)"; exit 1; }
# netgen-lvs:PDK flow 與 open_pdks 文件慣用的名稱(多數發行版以 symlink 提供)
ln -sf netgen "$OUTPUT_DIR/bin/netgen-lvs"

#!/usr/bin/env bash
# magic — VLSI 版圖編輯/DRC/寄生萃取(ext2spice、ext2sim 隨附)
# - 無 GUI(--with-x=no):離線機不需 X11/OpenGL/cairo;Tcl 直譯器接 vendored 靜態 tcl
# - 可搬遷:magic 以 argv0 推得執行檔位置,Tcl 腳本(lib/magic/tcl)與
#   tech 路徑(share/magic/sys)皆相對於該位置解析 → DESTDIR 佈進套件即可
set -e
cd "$(prepare_src magic)"

export CPPFLAGS="-I$LIBS_ROOT/tcl/include -I$LIBS_ROOT/zlib/include ${CPPFLAGS:-}"
export LDFLAGS="-L$LIBS_ROOT/zlib/lib ${LDFLAGS:-}"
# darwin:static libtcl8.6.a 的 tclMacOSXNotify 引用 CoreFoundation/CoreServices(與 yosys/OpenSTA 同坑)
[ "$ARCH_BASE" = "darwin" ] && export LDFLAGS="-framework CoreFoundation -framework CoreServices $LDFLAGS"

./configure --prefix=/ \
    --with-x=no \
    --with-interpreter=tcl \
    --with-tcl="$LIBS_ROOT/tcl/lib" \
    --with-opengl=no \
    --with-cairo=no \
    --disable-locking
make -j"$NPROC"
make DESTDIR="$OUTPUT_DIR" install
# bin/{magic,ext2spice,ext2sim} 是 wrapper script:Tcl 目錄預設值 = configure 時的
# prefix 絕對路徑(prefix=/ → "//lib/magic/tcl",搬遷後失效)。改成相對 wrapper 自身
# 位置解析,並把 CAD_ROOT 匯出給 binary — magicdnull/magicexec 自己經
# MagicTclDir()(tcltk/tcldir.h)用「$CAD_ROOT/magic/tcl」找 magic.tcl 與
# tclmagic 函式庫,否則退回編譯期 TCL_DIR(無效)→ 所有 magic 指令
# "invalid command name"(2026-12-13 實證)。Magic 用法:Tcl 指令走 stdin,
# 不吃腳本檔參數(會當成 layout 名)
# "invalid command name"(2026-12-13 實證)。
# CAD_ROOT 必須直接重算:上游 wrapper 開頭把 $CAD_ROOT/magic/tcl 接進 TCL_MAG_DIR,
# 若從後者反推會多出一層 magic/。
# 用法註記:Magic 的 Tcl 指令走 stdin,不吃腳本檔參數(會當成 layout 名)。
for w in magic ext2spice ext2sim; do
    sed_i 's|^TCL_MAG_DIR=${CAD_ROOT}/magic/tcl$|CAD_ROOT="$(cd "$(dirname "$0")/../lib" \&\& pwd)"; export CAD_ROOT\nTCL_MAG_DIR=${CAD_ROOT}/magic/tcl|' \
        "$OUTPUT_DIR/bin/$w"
    grep -q 'CAD_ROOT="$(cd' "$OUTPUT_DIR/bin/$w" \
        || { echo "magic: wrapper $w 的 CAD_ROOT 修法未命中(上游格式變了)"; exit 1; }
done

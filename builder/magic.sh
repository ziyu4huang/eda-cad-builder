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

# 裸機(無系統 python3)時 configure 有兩處退化,同根因一起修:
# ①MCPP:s/scripts/configure 找不到 PYTHON3 就 fallback 成 "$CPP -x c" — cpp 吃不了
#   magic tech 檔的 `#` 註解(scmos/minimum.tech 生成即炸;2026-12-13 Linux docker 實證,
#   darwin 因系統有 python 蒙混過)。以絕對路徑覆寫 PYTHON3 → MCPP = preproc.py
# ②@PYTHON3@:scripts/makedbh.in 的 shebang 被換成字面 "no" → make 第一步即死
#   (configure 收到 PYTHON3 後本來就會指對;sed 留作雙保險)
export PYTHON3="$STAGE_ROOT/bin/python3"
./configure --prefix=/ \
    --with-x=no \
    --with-interpreter=tcl \
    --with-tcl="$LIBS_ROOT/tcl/lib" \
    --with-opengl=no \
    --with-cairo=no \
    --disable-locking
# configure 在裸機(無系統 python3)時,AC_PATH_PROG 退化把 @PYTHON3@ 換成字面
# "no" → 生成檔 scripts/makedbh 的 shebang 變 "#!no",make 第一步(生成
# database/database.h)即死(2026-12-13 Linux docker 實證;darwin 因系統有 python
# 而蒙混過)。生成 @PYTHON3@ 的檔只有 scripts/makedbh;上方已 export PYTHON3,
# configure 應直接指對 — sed 為雙保險,shebang 直接指套件 python 絕對路徑
# 形態(patches/README.md 三形態):形態 3「生成物修正」,**不做成 patch** —
# scripts/makedbh 由 scripts/makedbh.in 於 configure 時生成,不在上游源碼樹裡;
# 且改寫值是 $STAGE_ROOT 的絕對路徑(隨安裝位置變動),patch 化會把路徑烤進 diff。
sed_i "s|^#!.*$|#!$STAGE_ROOT/bin/python3|" scripts/makedbh
grep -q "^#!$STAGE_ROOT/bin/python3" scripts/makedbh \
    || { echo "magic: scripts/makedbh 的 shebang 修法未命中(configure 輸出變了)"; exit 1; }
# configure 的 *-linux* 分支無條件 LDFLAGS=""(scripts/configure 的 SHLIB case)—
# env 的 -L zlib 被丟掉,tclmagic.so / magicexec 連結 "-lz" 找不到 vendored libz
# (2026-12-13 Linux docker 實證;darwin 分支保留 env LDFLAGS、且 macOS SDK 自帶
# libz 蒙混)。linux 的 defs.mak LDFLAGS 為空 → make CLI 變數覆寫(自動傳給子
# make)只補搜尋路徑,不動 tcl 等其他連結規格
# 同理 ${LIBS} 在 linux 也為空,且 tclmagic.so 的規則尾只有 `-lc ${LIBS} ${LIB_SPECS}`
# — ZLIB_FLAG 不在該規則上,`-lz` 得自己補:static libtcl8.6.a 的 exp/log/… 需要 -lm
# (排在 -ltcl8.6 之後;darwin 的 libSystem 內建 libm 蒙混)、tclmagic.so 內的
# calma/cif/ext2spice 引用 gzopen/gzdopen,要讓 ld 從 vendored libz.a 拉成員進 .so
# (縮小實驗證實:有 --version-script 也會拉,只是被 `local: *;` 藏成 local — 內部
# 引用照樣解析,不需要匯出)。⚠️ CLI 覆寫 LIBS 會蓋掉 defs.mak 的同名變數,兩個庫
# 都要帶齊;2026-12-13 Linux docker run #9/#10 實證(只補 -lm → clean.log 報
# "tclmagic.so: undefined symbol: gzopen")
LDFLAGS_MAKE_ARGS=()
[ "$ARCH_BASE" = "linux" ] && LDFLAGS_MAKE_ARGS=("LDFLAGS=-L$LIBS_ROOT/zlib/lib" "LIBS=-lm -lz")
# ⚠️ bash 3.2 + set -u:空陣列 "${arr[@]}" 直接展開 = unbound variable(4.4 前
# 的既有行為;2026-12-14 darwin 冷建首測即炸 magic 8s — darwin 端此前從未走過
# 全量冷路徑)。${arr[@]+…} = 展開前先測綁定:空陣列 → 零參數,非空 → 逐元素,
# bash 3.2/5.x 兩平台皆安全
make -j"$NPROC" ${LDFLAGS_MAKE_ARGS[@]+"${LDFLAGS_MAKE_ARGS[@]}"}
make DESTDIR="$OUTPUT_DIR" install ${LDFLAGS_MAKE_ARGS[@]+"${LDFLAGS_MAKE_ARGS[@]}"}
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

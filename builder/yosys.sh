#!/usr/bin/env bash
# yosys — RTL 綜合核心(v0.71 起上游捨 GNUmakefile,改 CMake 建置;含樹內 ABC)
# 內建 sv-elab(read_slang;slang 核心 v12.1)= 現代 SV(Ibex 的套件限定型別等)的
# 綜合前端。0.44 → v0.71 的決定紀錄與旗標對照見 docs/sv-frontend.md
# readline 兩平台皆關:0.44 時代 darwin 的 LINK_CURSES 耦合與 linux 的無 ncurses
# 問題一併消除(verify/eqy/sby 全走 -p/-c 非互動模式,不需要行編輯)
set -e
cd "$(prepare_src yosys)"

# v0.71 的 YosysAbcSubmodule.cmake 驗 abc/.gitcommit 必須是 hex sha(發布 tarball
# 由 git archive 展開 $Format:%H$;vendored 樹留著未展開的佔位符 → 判 "unknown"
# = configure FATAL)。寫入 v0.71 pin 的 abc gitlink;升級 yosys 時同步更新此值
# (0.44 時代的 Makefile 只要求「非佔位符字串」,寫 "vendored" 即可 — 新版不行)
echo "49fcbf728ce9a39ee8e097a2c5c4c73afab2566c" > abc/.gitcommit
grep -qE "^[0-9a-fA-F]{40}$" abc/.gitcommit

# 探測族:CMake 以 pkg_config_import 找 zlib/libffi/tcl(vendored .pc);find_package
# 找 Python3 Interpreter(生成腳本用)與 FLEX/BISON(REQUIRED;run_component 已把
# _toolchain/bin 前置 PATH)。STAGE_ROOT/bin 前置 = 套件 python 優先於系統/brew
export PATH="$STAGE_ROOT/bin:$PATH"
export PKG_CONFIG_PATH="$LIBS_ROOT/zlib/lib/pkgconfig:$LIBS_ROOT/libffi/lib/pkgconfig:$LIBS_ROOT/tcl/lib/pkgconfig:${PKG_CONFIG_PATH:-}"

# darwin:vendored static libtcl8.6.a 的 tclMacOSXNotify 引用 CoreFoundation/
# CoreServices(與 OpenSTA/netgen 同坑);tcl.pc 只在 --static 模式才帶
# Libs.private,CMake 的 pkg_check_modules 不加 → 以 LDFLAGS(env)注入
# CMAKE_EXE/SHARED_LINKER_FLAGS
if [ "$ARCH_BASE" = "darwin" ]; then
    export LDFLAGS="-framework CoreFoundation -framework CoreServices ${LDFLAGS:-}"
fi

# 上游把 PkgConfig::{zlib,tcl} 只 link 進 kernel target,INTERFACE include 不一定
# 傳到 passes/ 等消費 target(darwin 靠 SDK 的 zlib.h/tcl.h 蒙混,Linux 裸機
# `fatal error: zlib.h: No such file or directory`,2026-12-13 實證)→ 全域補
# vendored include(與 opensta/openroad 同手法)
export CXXFLAGS="-I$LIBS_ROOT/zlib/include -I$LIBS_ROOT/tcl/include ${CXXFLAGS:-}"

# ⚠️ configure 的 prefix 不能給 "/"(GNUInstallDirs 在 CMake 4 對 prefix=/ 有特例:
# 相對安裝路徑會被加 usr/ 前綴 → DESTDIR 佈局變 stage/usr/bin)。用 /usr configure
# (相對 dest = bin、share/yosys;yosys-config 吐 /usr/... 路徑,eqy.sh 的 sed 對應),
# install 期以 --prefix / 折回 stage 根 — 與其他組件的 prefix=/ + DESTDIR 契約等價
cmake -B build \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DYOSYS_USE_BUNDLED_LIBS=ON \
    -DYOSYS_WITHOUT_READLINE=ON \
    -DYOSYS_ENABLE_UNIT_TESTS=OFF \
    -DYOSYS_WITHOUT_SLANG=OFF

cmake --build build --parallel "$NPROC"
DESTDIR="$OUTPUT_DIR" cmake --install build --prefix /

# 裝齊檢查:bin 四件 + share 資料 + smtbmc 的 python 模組(v0.71 smtio 已原生支援
# bitwuzla,0.44 時代的 smtio.py 旗標 patch 不再需要)
ls "$OUTPUT_DIR/bin/yosys" "$OUTPUT_DIR/bin/yosys-abc" "$OUTPUT_DIR/bin/yosys-config" \
   "$OUTPUT_DIR/bin/yosys-smtbmc" "$OUTPUT_DIR/share/yosys/python3/smtio.py" >/dev/null \
   || { echo "yosys: stage 佈局與預期不符(v0.71 CMake 安裝規則變了)"; exit 1; }

# tests/tools/autotest.sh 的並行鎖用 bash4 FD 語法 `exec {lock}<...` + flock
# (util-linux;macOS 兩者皆無 — darwin 系統 bash 3.2 報 `exec: {lock}: not found`,
# 2026-12-13 實證 8 個 .v suite 全炸)。換成 mkdir 原子鎖(語意等價:序列化
# cmp_tbdata 編譯;鎖內失敗也解鎖)。建置樹 patch — regression.sh 以 _builds 樹跑
"$STAGE_ROOT/bin/python3" - tests/tools/autotest.sh <<'EOF'
import sys
p = sys.argv[1]
s = open(p).read()
old = """exec {lock}<"$toolsdir"; flock "$lock" 1>&2
if [ ! -f "$toolsdir/cmp_tbdata" -o "$toolsdir/cmp_tbdata.c" -nt "$toolsdir/cmp_tbdata" ]; then
	( set -ex; ${CXX:-g++} -Wall ${CPPFLAGS} ${CXXFLAGS:-} -o "$toolsdir/cmp_tbdata" "$toolsdir/cmp_tbdata.c"; ) || exit 1
fi
flock -u "$lock"; exec {lock}>&-"""
new = """# portable lock (was: bash4 `exec {lock}<...` + util-linux flock - neither exists
# on bare macOS; see builder/yosys.sh)
while ! mkdir "$toolsdir/.autotest_lock" 2>/dev/null; do sleep 1; done
if [ ! -f "$toolsdir/cmp_tbdata" -o "$toolsdir/cmp_tbdata.c" -nt "$toolsdir/cmp_tbdata" ]; then
	( set -ex; ${CXX:-g++} -Wall ${CPPFLAGS} ${CXXFLAGS:-} -o "$toolsdir/cmp_tbdata" "$toolsdir/cmp_tbdata.c"; ) \\
		|| { rmdir "$toolsdir/.autotest_lock" 2>/dev/null; exit 1; }
fi
rmdir "$toolsdir/.autotest_lock\""""
if old in s:
    s = s.replace(old, new)
    open(p, "w").write(s)
    print("autotest.sh portable-lock patch OK")
elif new in s:
    print("autotest.sh portable-lock patch already applied")
else:
    print("autotest.sh lock pattern mismatch(上游改了鎖的寫法)", file=sys.stderr)
    sys.exit(1)
EOF

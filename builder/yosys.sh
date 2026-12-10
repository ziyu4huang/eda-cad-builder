#!/usr/bin/env bash
# yosys — RTL 綜合核心(yosys-0.44 用 Makefile 建置;含樹內 ABC)
# readline/zlib 連 vendored 靜態庫;flex/bison/pkg-config 用 _toolchain。
set -e
cd "$(prepare_src yosys)"

# vendored readline/zlib 優先於系統/brew(離線機一致性)
# 注意:yosys Makefile 用 LINKFLAGS(非 LDFLAGS);env 值會排在 brew -L 之前,
# 確保 -lreadline/-lz 命中 vendored 靜態庫而非 brew dylib(否則套件不可搬遷)
export CXXFLAGS="-I$LIBS_ROOT/zlib/include -I$LIBS_ROOT/readline/include ${CXXFLAGS:-}"
export LINKFLAGS="-L$LIBS_ROOT/zlib/lib -L$LIBS_ROOT/readline/lib ${LINKFLAGS:-}"

case "$ARCH_BASE" in
    darwin) make config-clang ;;
    *)      make config-gcc ;;
esac

# vendored 樹無 .git:以「tarball 來源」標記通過 check-git-abc
# (Makefile 視非佔位符 .gitcommit 為 release tarball 佈局)
echo "vendored" > abc/.gitcommit

# ENABLE_PLUGINS=0:plugins 依賴 libffi — 捨去以避免 brew libffi 依賴汙染
# 套件可搬遞性,並與離線機(無 libffi dev)行為一致
# ENABLE_TCL=0:Tcl 介面需 tcl.h(MVP 不需要;離線機無 brew/無 tcl-dev 時會編譯失敗)
# darwin:LINK_CURSES=1(vendored readline 的 tgetstr/tputs 需連 libcurses;ABC 亦同)
# linux:ENABLE_READLINE=0 — 離線 Linux 通常無 ncurses/termcap dev,readline 靜態庫
#        的 curses 依賴無解;捨 readline 換穩定(互動 shell 退步為純 stdin)
# ABC_USE_NO_READLINE=1:同上,ABC 端也不連 readline
case "$ARCH_BASE" in
    darwin) EXTRA_MAKE=(LINK_CURSES=1 ENABLE_TCL=0 "ABCMKARGS+=ABC_USE_NO_READLINE=1") ;;
    *)      EXTRA_MAKE=(ENABLE_READLINE=0 ENABLE_TCL=0 "ABCMKARGS+=ABC_USE_NO_READLINE=1") ;;
esac
make -j"$NPROC" PREFIX=/ ENABLE_PLUGINS=0 "${EXTRA_MAKE[@]}"
make install PREFIX=/ DESTDIR="$OUTPUT_DIR" ENABLE_PLUGINS=0 "${EXTRA_MAKE[@]}"

# mac 上 share 路徑已進 binary;確認 abc 一併裝入
ls -la "$OUTPUT_DIR/bin" | head -10

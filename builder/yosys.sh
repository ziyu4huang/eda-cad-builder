#!/usr/bin/env bash
# yosys — RTL 綜合核心(yosys-0.44 用 Makefile 建置;含樹內 ABC)
# readline/zlib 連 vendored 靜態庫;flex/bison/pkg-config 用 _toolchain。
set -e
cd "$(prepare_src yosys)"

# vendored readline/zlib 優先於系統/brew(離線機一致性)
export CXXFLAGS="-I$LIBS_ROOT/zlib/include -I$LIBS_ROOT/readline/include ${CXXFLAGS:-}"
export LDFLAGS="-L$LIBS_ROOT/zlib/lib -L$LIBS_ROOT/readline/lib ${LDFLAGS:-}"

case "$ARCH_BASE" in
    darwin) make config-clang ;;
    *)      make config-gcc ;;
esac

# vendored 樹無 .git:以「tarball 來源」標記通過 check-git-abc
# (Makefile 視非佔位符 .gitcommit 為 release tarball 佈局)
echo "vendored" > abc/.gitcommit

# ENABLE_PLUGINS=0:plugins 依賴 libffi — 捨去以避免 brew libffi 依賴汙染
# 套件可搬遞性,並與離線機(無 libffi dev)行為一致
# darwin 補 LINK_CURSES=1:vendored readline 的 tgetstr/tputs 需連 libcurses(ABC 亦同)
case "$ARCH_BASE" in
    darwin) EXTRA_MAKE=(LINK_CURSES=1) ;;
    *)      EXTRA_MAKE=(LINK_TERMCAP=1) ;;
esac
make -j"$NPROC" PREFIX=/ ENABLE_PLUGINS=0 "${EXTRA_MAKE[@]}"
make install PREFIX=/ DESTDIR="$OUTPUT_DIR" ENABLE_PLUGINS=0 "${EXTRA_MAKE[@]}"

# mac 上 share 路徑已進 binary;確認 abc 一併裝入
ls -la "$OUTPUT_DIR/bin" | head -10

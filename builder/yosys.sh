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

# ENABLE_PLUGINS=0:plugins 依賴 libffi — 捨去以避免 brew libffi 依賴汙染
# 套件可搬遞性,並與離線機(無 libffi dev)行為一致
make -j"$NPROC" PREFIX=/ ENABLE_PLUGINS=0
make install PREFIX=/ DESTDIR="$OUTPUT_DIR" ENABLE_PLUGINS=0

# mac 上 share 路徑已進 binary;確認 abc 一併裝入
ls -la "$OUTPUT_DIR/bin" | head -10

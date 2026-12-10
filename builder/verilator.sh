#!/usr/bin/env bash
# verilator — Verilog→C++ 模擬器(git tree:需 autoconf 生成 configure)
set -e
cd "$(prepare_src verilator)"

# macOS 的 flex 無 flex_include 目錄,關閉該檢查(上游 darwin 同款修正)
if [ "$ARCH_BASE" = "darwin" ]; then
    sed_i 's,test -f "\$flex_include/FlexLexer.h",false,g' configure.ac
fi

autoconf
./configure --prefix=/
make DESTDIR="$OUTPUT_DIR" -j"$NPROC"
make DESTDIR="$OUTPUT_DIR" prefix=/ -j"$NPROC" install

# verilated.mk 內嵌建置機絕對路徑 → 一般化(上游同款修正)
MK="$OUTPUT_DIR/share/verilator/include/verilated.mk"
sed_i 's,AR = '${AR:-ar}',AR = ar,g' "$MK"
sed_i 's,CXX = '${CXX:-c++}',CXX = g++,g' "$MK"
sed_i 's,LINK = '${CXX:-c++}',LINK = g++,g' "$MK"
sed_i 's,PERL = /usr/bin/perl,PERL = perl,g' "$MK"
sed_i 's,PYTHON3 = /usr/bin/python3,PYTHON3 = python3,g' "$MK"

if [ "$ARCH_BASE" = "darwin" ]; then
    # 讓產出可在較舊編譯器上使用(上游同款修正)
    sed_i 's,-Wno-bool-operation,,g' "$MK"
    sed_i 's,-Wno-tautological-bitwise-compare,,g' "$MK"
fi

cp "$OUTPUT_DIR"/bin/*_bin* "$OUTPUT_DIR/share/verilator/bin/" 2>/dev/null || true

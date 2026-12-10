#!/usr/bin/env bash
# verilator — Verilog→C++ 模擬器(git tree:需 autoconf 生成 configure)
set -e
cd "$(prepare_src verilator)"

# configure 前置檢查需要 python3(self-contained:用套件 python)
export PATH="$STAGE_ROOT/bin:$PATH"

# 註:上游 darwin 會 patch 掉 configure 的 FlexLexer.h 檢查,但那適用於
# 「系統自帶 FlexLexer.h」的 docker 環境;離線機上必須保留該檢查,
# 讓編譯統一吃到 _toolchain/include/FlexLexer.h(與生成 scanner 的 flex 同版)。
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

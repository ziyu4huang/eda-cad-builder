#!/usr/bin/env bash
# iverilog — 事件驅動 Verilog 模擬器(git tree:需 autoconf + gperf 生成 configure)
set -e
cd "$(prepare_src iverilog)"

# 新 clang 把 implicit-function-declaration 視為錯誤(上游 darwin 同款修正)
if [ "$ARCH_BASE" = "darwin" ]; then
    export CFLAGS="-Wno-implicit-function-declaration ${CFLAGS:-}"
fi

sh autoconf.sh
./configure --prefix=/ --enable-libvvp
make -j"$NPROC"
make DESTDIR="$OUTPUT_DIR" install

# vvp.conf 內含絕對路徑旗標,移除(上游同款修正)
sed_i -re 's|^flag:VVP_EXECUTABLE=.*$||g' \
    "$OUTPUT_DIR/lib/ivl/vvp.conf" "$OUTPUT_DIR/lib/ivl/vvp-s.conf"

if [ "$ARCH_BASE" = "darwin" ]; then
    # iverilog-vpi 是 shell script,把 configure 時的編譯器路徑一般化
    sed_i 's,CC="'${CC:-cc}',CC="clang",g' "$OUTPUT_DIR/bin/iverilog-vpi"
    sed_i 's,CXX="'${CXX:-c++}',CXX="clang++",g' "$OUTPUT_DIR/bin/iverilog-vpi"
    # libvvp dylib 重定位:@loader_path 相對
    dylib=$(ls "$OUTPUT_DIR"/lib/libvvp*.dylib 2>/dev/null | head -1)
    if [ -n "$dylib" ]; then
        install_name_tool -id "@loader_path/../lib/$(basename "$dylib")" "$dylib"
        install_name_tool -change "/lib/$(basename "$dylib")" \
            "@executable_path/../lib/$(basename "$dylib")" "$OUTPUT_DIR/bin/vvp"
    fi
fi

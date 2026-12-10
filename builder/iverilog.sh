#!/usr/bin/env bash
# iverilog — 事件驅動 Verilog 模擬器(git tree:需 autoconf + gperf 生成 configure)
set -e
cd "$(prepare_src iverilog)"

# 新 clang 把 implicit-function-declaration 視為錯誤(上游 darwin 同款修正)
if [ "$ARCH_BASE" = "darwin" ]; then
    export CFLAGS="-Wno-implicit-function-declaration ${CFLAGS:-}"
fi

sh autoconf.sh
# Linux:vvp 依裸名 libvvp.so;套件搬遷由 environment 腳本的 LD_LIBRARY_PATH 解決
# ($ORIGIN rpath 會被 make 變數展開破壞,故不注入)
# 另:iverilog v13 的 ivl 連結把 t-dll-proc.o 列兩次 — macOS ld64 容忍、
# GNU ld 報 multiple definition,故 Linux 連結加 --allow-multiple-definition
if [ "$ARCH_BASE" = "darwin" ]; then
    ./configure --prefix=/ --enable-libvvp
else
    ./configure --prefix=/ --enable-libvvp LDFLAGS='-Wl,--allow-multiple-definition'
fi
make -j"$NPROC"
make DESTDIR="$OUTPUT_DIR" install

# vvp.conf 內含絕對路徑旗標,移除(上游同款修正)
sed_i -re 's|^flag:VVP_EXECUTABLE=.*$||g' \
    "$OUTPUT_DIR/lib/ivl/vvp.conf" "$OUTPUT_DIR/lib/ivl/vvp-s.conf"

if [ "$ARCH_BASE" = "darwin" ]; then
    # iverilog-vpi 是 shell script,把 configure 時的編譯器路徑一般化
    sed_i 's,CC="'${CC:-cc}',CC="clang",g' "$OUTPUT_DIR/bin/iverilog-vpi"
    sed_i 's,CXX="'${CXX:-c++}',CXX="clang++",g' "$OUTPUT_DIR/bin/iverilog-vpi"
    # iverilog 13 在 darwin 也輸出 libvvp.so;vvp 以裸名引用 → 改 @ 相對路徑(可搬遷)
    # (glob 不匹配時 ls 回非 0,assignment 會觸發 set -e — 加 || true)
    libvvp=$(ls "$OUTPUT_DIR"/lib/libvvp.so* 2>/dev/null | head -1 || true)
    if [ -n "$libvvp" ]; then
        b=$(basename "$libvvp")
        install_name_tool -id "@loader_path/../lib/$b" "$libvvp" || true
        install_name_tool -change "$b" "@executable_path/../lib/$b" \
            "$OUTPUT_DIR/bin/vvp" || true
    fi
fi

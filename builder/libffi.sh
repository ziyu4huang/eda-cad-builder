#!/usr/bin/env bash
# libffi — yosys plugins(ENABLE_PLUGINS)與 CPython ctypes 的 ffi 後端(靜態庫)
# git checkout 無預生成 configure:用 _toolchain 的 autoconf/automake/libtool 自動生成
set -e
cd "$(prepare_src libffi)"

# libffi 的 autogen.sh 需要 autoreconf(_toolchain 已提供)
./autogen.sh

# 免 texinfo:git checkout 不含預生成的 doc/libffi.info,make 會想用 makeinfo 重生
# (離線機沒有 texinfo)。預先 touch 讓 info 視為已存在且較新 → 規則跳過。
mkdir -p doc && touch doc/libffi.info

# -fPIC:static libffi 最終被拉進 shared 物(x86_64 Linux 的 CPython shared
# libpython → _ctypes module、pytrellis .so)— 非 PIC 在 x86_64 直接
# relocation error(darwin/arm64 本就 PIC 無感,兩平台統一顯式)
./configure --prefix="$LIBS_ROOT/libffi" \
    --disable-shared \
    --enable-static \
    CFLAGS="-O2 -fPIC"
make -j"$NPROC" MAKEINFO=true >/dev/null
make install MAKEINFO=true >/dev/null

# yosys 以 pkg-config 查 libffi;.pc 隨 install 進 $LIBS_ROOT/libffi/lib/pkgconfig
ls "$LIBS_ROOT/libffi/lib/" | head -5

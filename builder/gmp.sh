#!/usr/bin/env bash
# gmp — yices / bitwuzla 的大整數庫(靜態)
# bitwuzla(meson)以 pkg-config dependency('gmp') 查找;gmp 官方不裝 .pc → 自寫一份
set -e
cd "$(prepare_src gmp)"

./configure --prefix="$LIBS_ROOT/gmp" \
    --disable-shared \
    --enable-static \
    --enable-cxx \
    --with-pic \
    CFLAGS="-O2"
make -j"$NPROC" >/dev/null
make install >/dev/null

mkdir -p "$LIBS_ROOT/gmp/lib/pkgconfig"
cat > "$LIBS_ROOT/gmp/lib/pkgconfig/gmp.pc" <<EOF
prefix=$LIBS_ROOT/gmp
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: gmp
Description: GNU Multiple Precision Arithmetic Library
Version: 6.3.0
Libs: -L\${libdir} -lgmp
Cflags: -I\${includedir}
EOF

ls "$LIBS_ROOT/gmp/lib" | head -5

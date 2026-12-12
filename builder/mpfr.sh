#!/usr/bin/env bash
# mpfr — bitwuzla 0.9.1 要求 >=4.2.1(依 vendored gmp,靜態)
set -e
cd "$(prepare_src mpfr)"

export CPPFLAGS="-I$LIBS_ROOT/gmp/include ${CPPFLAGS:-}"
export LDFLAGS="-L$LIBS_ROOT/gmp/lib ${LDFLAGS:-}"

./configure --prefix="$LIBS_ROOT/mpfr" \
    --disable-shared \
    --enable-static \
    --with-pic \
    CFLAGS="-O2"
make -j"$NPROC" >/dev/null
make install >/dev/null

# mpfr.pc 的 Libs: 帶裸 -lgmp(configure 只見 LDFLAGS 沒記 gmp 路徑);
# bitwuzla(meson)依 .pc 連結 → 補上 vendored gmp 的 -L
sed_i "s|^Libs:.*|Libs: -L\${libdir} -lmpfr -L$LIBS_ROOT/gmp/lib -lgmp|" \
    "$LIBS_ROOT/mpfr/lib/pkgconfig/mpfr.pc"
grep -q "^Libs:.*$LIBS_ROOT/gmp/lib" "$LIBS_ROOT/mpfr/lib/pkgconfig/mpfr.pc"

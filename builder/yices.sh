#!/usr/bin/env bash
# yices — SMT solver(smtbmc 引擎;vendored GMP 靜態連結 → 可搬遷)
# git checkout 無 configure:用 _toolchain autoconf 由 configure.ac 生成(autothing)
set -e
cd "$(prepare_src yices)"

[ -x ./configure ] || autoconf

# --with-static-gmp=<libgmp.a 完整路徑>:靜態連結(configure.ac 明載的選項)
# CPPFLAGS 帶 vendored gmp.h:configure 的 usability 檢測(AC_RUN_IFELSE)需要它;
# LDFLAGS 給後續無條件的 `__gmpz_cmp in -lgmp` 檢查(靜態樹無 dylib,連 .a 即可)
./configure --prefix=/ \
    --with-static-gmp="$LIBS_ROOT/gmp/lib/libgmp.a" \
    CPPFLAGS="-I$LIBS_ROOT/gmp/include" \
    LDFLAGS="-L$LIBS_ROOT/gmp/lib" \
    CFLAGS="-O2"

make -j"$NPROC" >/dev/null
make install DESTDIR="$OUTPUT_DIR" >/dev/null

# libyices*.a(開發用靜態庫)不進套件;binaries 保留
# (注意:絕不可 rm -rf 整個 lib/ — stage/lib 還有 python stdlib 等其他組件的產物)
rm -f "$OUTPUT_DIR"/lib/libyices*.a 2>/dev/null || true

for b in yices yices-sat yices-smt2; do
    [ -f "$OUTPUT_DIR/bin/$b" ] && "$STRIP" "$OUTPUT_DIR/bin/$b" 2>/dev/null || true
done
"$OUTPUT_DIR/bin/yices-smt2" --version

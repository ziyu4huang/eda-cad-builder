#!/usr/bin/env bash
# python — 套件內 CPython runtime(建置序列第一個組件;之後一切 python 都用它)
# - static libpython 連進 bin/python3:prefix 由 argv0 推導 → 抽到任意路徑即可用
# - ctypes 連 vendored libffi(libffi 需先建);zlib 模組連 vendored zlib
# - --without-ensurepip + --disable-test-modules:套件樹由 builder 完整安裝,離線無 pip/ssl 需求
# - 之後所有建置期 python(meson/pytrellis/chipdb bba)一律用 $STAGE_ROOT/bin/python3
set -e
cd "$(prepare_src cpython)"

# vendored libffi/zlib/sqlite 給 configure 探測(ctypes、zlib、_sqlite3 模組)
# LDFLAGS 額外帶 pthread/dl/m:靜態 libsqlite3.a 的連結檢測(-lsqlite3)需要這些依賴
export PKG_CONFIG_PATH="$LIBS_ROOT/libffi/lib/pkgconfig:$LIBS_ROOT/zlib/lib/pkgconfig:$LIBS_ROOT/sqlite/lib/pkgconfig:${PKG_CONFIG_PATH:-}"
export CPPFLAGS="-I$LIBS_ROOT/libffi/include -I$LIBS_ROOT/zlib/include -I$LIBS_ROOT/sqlite/include ${CPPFLAGS:-}"
export LDFLAGS="-L$LIBS_ROOT/libffi/lib -L$LIBS_ROOT/zlib/lib -L$LIBS_ROOT/sqlite/lib -lpthread -ldl -lm ${LDFLAGS:-}"

./configure --prefix=/ \
    --without-ensurepip \
    --disable-test-modules \
    CFLAGS="-O2"

make -j"$NPROC" >/dev/null
make install DESTDIR="$OUTPUT_DIR" >/dev/null

# 驗證:套件 python 可啟動、ctypes(連 libffi)與 zlib 可載入
"$OUTPUT_DIR/bin/python3" -V
"$OUTPUT_DIR/bin/python3" -c 'import ctypes, zlib; print("python runtime smoke OK: ctypes+zlib")'

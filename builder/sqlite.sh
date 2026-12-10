#!/usr/bin/env bash
# sqlite — CPython _sqlite3 模組的後端(靜態;→ _libs/sqlite,建置期依賴)
set -e
cd "$(prepare_src sqlite)"

./configure --prefix="$LIBS_ROOT/sqlite" \
    --disable-shared \
    --enable-static \
    CFLAGS="-O2 -fPIC"
make -j"$NPROC" >/dev/null
make install >/dev/null

# 靜態 libsqlite3.a 依賴 pthread/dl/m;CPython configure 的 -lsqlite3 連結檢測
# 只用 pkg-config 的 Libs → 把依賴按序補進 .pc(檢測順序:sqlite3 → 依賴)
sed_i "s|^Libs:.*|Libs: -L\${libdir} -lsqlite3 -lpthread -ldl -lm|" \
    "$LIBS_ROOT/sqlite/lib/pkgconfig/sqlite3.pc"
grep "^Libs" "$LIBS_ROOT/sqlite/lib/pkgconfig/sqlite3.pc"

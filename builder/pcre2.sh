#!/usr/bin/env bash
# pcre2 — swig 4.3 的正則依賴,靜態庫 → _libs/pcre2(swig 經 pcre2-config 找到)
set -e
cd "$(prepare_src pcre2)"

./configure --prefix="$LIBS_ROOT/pcre2" \
    --disable-shared --enable-static \
    --disable-cpp
make -j"$NPROC" >/dev/null
make install >/dev/null

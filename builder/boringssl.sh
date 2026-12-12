#!/usr/bin/env bash
# boringssl — XLS big_int(DSLX 大常數)的 BN_* bignum 後端;只建靜態 libcrypto
# (ssl/pki 一併編譯是 install 規則要求,但不佈 pki headers;測試全關 — 免 Go)
# pin 與建置面說明見 tools/vendor.sh Phase 5 與 docs/pitfalls.md
set -e
src="$(prepare_src boringssl)"
cmake -B build -S "$src" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/boringssl" \
    -DBUILD_TESTING=OFF \
    -DFIPS=OFF \
    -DBUILD_SHARED_LIBS=OFF \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_INSTALL_INCLUDEDIR=include
cmake --build build --target crypto ssl bssl -j"$NPROC" >/dev/null
cmake --install build >/dev/null
# install 規則會把 headers 全佈(include/openssl/…)— 夠用;確保 libcrypto 在位
[ -f "$LIBS_ROOT/boringssl/lib/libcrypto.a" ] || die "boringssl: libcrypto.a 未產出"

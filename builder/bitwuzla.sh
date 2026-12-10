#!/usr/bin/env bash
# bitwuzla — SMT solver(meson;deps = vendored gmp/mpfr + 本地 subproject cadical/symfpu)
# 0.9.1 無 extra_libdirs 選項:cadical 與 symfpu 都以「本地 subproject」置入
# (放原始碼進 subprojects/<name>/,再疊 packagefiles overlay — 與上游 wrap 同構,零網路)
# gmp/mpfr 走 pkg-config(vendored .pc);gtest/mimalloc/cryptominisat 等全部關閉
set -e
src="$(prepare_src bitwuzla)"

for dep in symfpu cadical; do
    wrap="$src/subprojects/$dep.wrap"
    # wrap-file 有 directory = <name> 時,meson 在 subprojects/<name>/ 找原始碼
    # (wrap-git 無 directory → 用 dep 名);並寫入 wrap hash 檔免 re-download 檢查
    dirname=$(sed -n 's/^directory = //p' "$wrap" 2>/dev/null)
    [ -n "$dirname" ] || dirname="$dep"
    dep_src="$(prepare_src "$dep")"
    mkdir -p "$src/subprojects/$dirname"
    cp -R "$dep_src/." "$src/subprojects/$dirname/"
    cp -R "$src/subprojects/packagefiles/$dep/." "$src/subprojects/$dirname/"
    hash=$(shasum -a 256 "$wrap" 2>/dev/null | awk '{print $1}' \
        || sha256sum "$wrap" | awk '{print $1}')
    [ -n "$hash" ] && printf '%s\n' "$hash" > "$src/subprojects/$dirname/.meson-subproject-wrap-hash.txt"
done

export PATH="$LIBS_ROOT/ninja/bin:$STAGE_ROOT/bin:$PATH"
export PKG_CONFIG_PATH="$LIBS_ROOT/gmp/lib/pkgconfig:$LIBS_ROOT/mpfr/lib/pkgconfig:${PKG_CONFIG_PATH:-}"

"$STAGE_ROOT/bin/python3" "$LIBS_ROOT/meson/meson.py" setup build "$src" \
    --buildtype=release \
    --prefix=/ \
    -Ddefault_library=static \
    -Dpython=false \
    -Dtesting=disabled \
    -Dunit_testing=disabled \
    -Dmimalloc=false \
    -Dstrip=false

ninja -C build
DESTDIR="$OUTPUT_DIR" ninja -C build install

"$STRIP" "$OUTPUT_DIR/bin/bitwuzla" || true
"$OUTPUT_DIR/bin/bitwuzla" --version | head -3

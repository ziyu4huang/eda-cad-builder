#!/usr/bin/env bash
# z3 — SMT solver(smtbmc 引擎;靜態連結,單一 z3 binary)
# Z3_INCLUDE_GIT_HASH/DESCRIBE=OFF:vendored 樹無 .git,避免 cmake 找 git describe
set -e
cd "$(prepare_src z3)"

# --- <format> 相容層(libstdc++ 13 起才有 <format>;gcc11 裸機 Linux 必炸)---
# z3 5.5.0 在 6 個 src/ast/*.cpp 直接 `#include <format>` + std::format,而 gcc11
# 的 libstdc++ 沒有 <format>(RH8 devtoolset、Ubuntu 22.04 預設 gcc 皆中)。
# 無 <format> 時改用 repo 內既有的 fmt 11(spdlog bundled fmt,與 opensta.sh 同
# 來源)以 FMT_HEADER_ONLY 提供真實 std::format 語意(取代舊版 ostringstream
# 最小實作):z3 的 29 個呼叫端參數全為 unsigned/int/std::string/const char*,
# fmt 原生支援,format spec / compile-time 檢查也與 std 一致。有真 <format>
# (macOS clang / gcc13+)就原封轉入,行為不變。相容層標頭與 include 改寫已
# 物化為 patches/z3/(2026-12-20,上游升級 rebase 重放);此處僅留 fmt 佈置。
# vendor 樹維持原樣(便於上游升級)。
# fmt 佈置維持 inline(依賴覆蓋,非源碼修改):內容來自另一 vendored 組件
# (spdlog bundled fmt),patch 無法表達「來源在別的組件」;移除上游 src/util/fmt
# 後原地複製。
rm -rf src/util/fmt
FMT_SRC="$SRC_DIR/spdlog/include/spdlog/fmt/bundled"
[ -f "$FMT_SRC/core.h" ] || { echo "spdlog bundled fmt 缺 core.h — vendor 樹異常" >&2; exit 1; }
cp -Rp "$FMT_SRC" src/util/fmt
# 相容層標頭(std_format_compat.h)與 6 個 src/ast/*.cpp 的 include 改寫已
# 物化為 patches/z3/0001-std-format-compat.patch(標準 glob 迴圈套用)
for p in "$PATCHES_DIR"/z3/*.patch; do
    echo "z3: applying $(basename "$p")"
    patch -d . -p1 < "$p"
done
# 斷言:patch 只改寫已知的 6 檔,擋不住上游新版新增含 <format> 的檔 —
# 保留此檢查,新檔出現時把該檔併進 patches/z3/0001 的改寫清單
if grep -rn '#include[[:space:]]*<format>' src/ 2>/dev/null; then
    die "z3 出現未改寫的 <format> include — 把該檔加進上方 sed 清單"
fi

# z3 的 configure/build 腳本需要 Python3 Interpreter(self-contained:用套件 python)
cmake -B build -S . \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/ \
    -DBUILD_SHARED_LIBS=OFF \
    -DZ3_INCLUDE_GIT_HASH=OFF \
    -DZ3_INCLUDE_GIT_DESCRIBE=OFF \
    -DZ3_BUILD_PYTHON_BINDINGS=OFF \
    -DZ3_USE_LIB_GMP=OFF \
    -DZ3_ENABLE_EXAMPLE_TARGETS=OFF \
    -DCMAKE_INSTALL_BINDIR=bin \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_INSTALL_INCLUDEDIR=include \
    -DCMAKE_INSTALL_PKGCONFIGDIR=lib/pkgconfig \
    -DCMAKE_INSTALL_Z3_CMAKE_PACKAGE_DIR=lib/cmake/z3 \
    -DPython3_EXECUTABLE="$STAGE_ROOT/bin/python3" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build build -j"$NPROC"
DESTDIR="$OUTPUT_DIR" cmake --install build

# 防禦:z3 的 GNUInstallDirs 若仍吐 usr/(版本差異)→ 併回套件根
if [ -d "$OUTPUT_DIR/usr" ]; then
    mkdir -p "$OUTPUT_DIR/share"
    cp -R "$OUTPUT_DIR/usr/share"/. "$OUTPUT_DIR/share"/ 2>/dev/null || true
    for d in bin lib include; do
        [ -d "$OUTPUT_DIR/usr/$d" ] && cp -R "$OUTPUT_DIR/usr/$d"/. "$OUTPUT_DIR/$d"/ || true
    done
    rm -rf "$OUTPUT_DIR/usr"
fi

"$STRIP" "$OUTPUT_DIR/bin/z3" || true
"$OUTPUT_DIR/bin/z3" -version

#!/usr/bin/env bash
# z3 — SMT solver(smtbmc 引擎;靜態連結,單一 z3 binary)
# Z3_INCLUDE_GIT_HASH/DESCRIBE=OFF:vendored 樹無 .git,避免 cmake 找 git describe
set -e
cd "$(prepare_src z3)"

# --- <format> 相容層(libstdc++ 13 起才有 <format>;gcc11 裸機 Linux 必炸)---
# z3 5.5.0 在 6 個 src/ast/*.cpp 直接 `#include <format>` + std::format,而 gcc11
# 的 libstdc++ 沒有 <format>。z3 的 29 個呼叫全為「{}」逐位替換(無 `{:` 規格、
# 無 `{{` escape)→ 無 <format> 時退回 ostringstream 最小實作;有真 <format>
# (macOS clang / gcc13+)就原封轉入,行為不變。建置期注入 compat header 並
# sed 改寫 include,vendor 樹維持原樣(便於上游升級)。
cat > src/util/format_compat.h <<'EOF'
// z3 <format> 相容層:libstdc++ 13+ / 新 libc++ 才有 <format>;gcc11 沒有。
// 有真 <format> 時原封轉入;沒有時提供「{} 逐位替換」最小 std::format
// (z3 5.5.0 的全部呼叫僅用 {} 佔位符)。-DZ3_FORMAT_SHIM_FORCE 強制走 shim
// 路徑(僅限「無 <format> 宣告」的編譯器測試用:gcc13+/libc++ 的標準庫標頭
// 會宣告真 std::format,與 shim 並存會 ambiguous)。由 builder/z3.sh 建置期
// 注入,vendor 樹維持原樣。
#pragma once

#if defined(Z3_FORMAT_SHIM_FORCE)
#  define Z3_HAVE_STD_FORMAT 0
#elif !defined(__has_include)
#  define Z3_HAVE_STD_FORMAT 0
#elif __has_include(<format>)
#  define Z3_HAVE_STD_FORMAT 1
#  include <format>
#else
#  define Z3_HAVE_STD_FORMAT 0
#endif

#if !Z3_HAVE_STD_FORMAT

#include <sstream>
#include <string>
#include <string_view>
#include <utility>

namespace std {
namespace z3_fmt_compat {

inline void fmt_next(basic_ostream<char>& os, string_view f) { os << f; }

template <class T, class... Rest>
void fmt_next(basic_ostream<char>& os, string_view f, T&& v, Rest&&... rest) {
    auto const pos = f.find('{');
    if (pos == string_view::npos) { os << f; fmt_next(os, string_view{}); return; }
    os << f.substr(0, pos);
    os << std::forward<T>(v);
    fmt_next(os, f.substr(pos + 2), std::forward<Rest>(rest)...);
}

} // namespace z3_fmt_compat

// 最小 std::format:僅支援「{}」佔位符。gcc11 無 <format> 時 std::format
// 未宣告,於 namespace std 補此定義是實務通用的相容手法。
template <class... Args>
string format(string_view fmt, Args&&... args) {
    ostringstream os;
    z3_fmt_compat::fmt_next(os, fmt, std::forward<Args>(args)...);
    return os.str();
}

} // namespace std

#endif // !Z3_HAVE_STD_FORMAT
EOF
sed_i -E 's|#include[[:space:]]*<format>|#include "util/format_compat.h"|' \
    src/ast/array_decl_plugin.cpp src/ast/seq_decl_plugin.cpp \
    src/ast/dl_decl_plugin.cpp src/ast/bv_decl_plugin.cpp \
    src/ast/datatype_decl_plugin.cpp src/ast/ast.cpp
# 斷言:樹內不得殘留任何裸 <format> include(新版本上游加了新檔也要接上)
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

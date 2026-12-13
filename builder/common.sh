#!/usr/bin/env bash
# builder/common.sh — 共用建置環境。
# 仿上游 oss-cad-suite-build src/base.py::executeBuild 的環境變數介面,
# 但改為 native build(無 docker)且原始碼全部來自 vendor/src(無網路)。
#
# 被 tools/build.sh source;組件腳本透過 run_component <name> 執行。
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORK_DIR="$REPO_ROOT"
SRC_DIR="$REPO_ROOT/vendor/src"
PATCHES_DIR="$REPO_ROOT/patches"
BUILDS_ROOT="$REPO_ROOT/_builds"
LIBS_ROOT="$REPO_ROOT/_libs"          # 靜態第三方庫安裝處(不進套件)
TOOLCHAIN_ROOT="$REPO_ROOT/_toolchain" # 建置期工具 autoconf/bison/flex
STAGE_ROOT="$REPO_ROOT/output/stage"   # 套件 staging 樹(= INSTALL_PREFIX 的 DESTDIR)
# NPROC:尊重外部設定(NPROC=8 tools/build.sh 可壓平行度;x86 host 記憶體吃緊時
# 開低,多組件並行編譯的 .o 尖峰遠大於單組件順序)
NPROC="${NPROC:-$( (sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null) | head -1 )}"
NPROC="${NPROC:-4}"

# ARCH: darwin-arm64 / darwin-x64 / linux-x64 / linux-arm64
UNAME_S="$(uname -s | tr '[:upper:]' '[:lower:]')"
UNAME_M="$(uname -m)"
case "$UNAME_S" in mingw*|msys*) echo "windows is not supported (MVP)" >&2; exit 1;; esac
ARCH_BASE="$UNAME_S"
case "$UNAME_M" in x86_64|amd64) UNAME_M="x64";; aarch64) UNAME_M="arm64";; esac
ARCH="${ARCH_BASE}-${UNAME_M}"
SHARED_EXT=".so"
[ "$ARCH_BASE" = "darwin" ] && SHARED_EXT=".dylib"
EXE=""
STRIP="strip"
[ "$ARCH_BASE" = "darwin" ] && STRIP=":"   # macOS strip 對 -o 產出常出問題,略

# BSD/GNU sed -i 差異包裝
# (用 uname 判斷而非 gsed 探測:Linux 上的 GNU sed 誤用 `-i ''` 會把
#  空 suffix 與 script 參數順序搞混;macOS BSD sed 則必需 `-i ''`)
if command -v gsed >/dev/null 2>&1 && [ "$(uname -s)" = "Darwin" ]; then
    sed_i() { gsed -i "$@"; }
elif [ "$(uname -s)" = "Darwin" ]; then
    sed_i() { sed -i '' "$@"; }
else
    sed_i() { sed -i "$@"; }
fi

log()  { printf '\033[32m==> \033[0m%s\n' "$*"; }
step() { printf '\033[34m -> \033[0m%s\n' "$*"; }
die()  { printf '\033[31m==> ERROR: \033[0m%s\n' "$*" >&2; exit 1; }

# 組件建置:每組件乾淨的 BUILD_DIR,install 直接落到 STAGE_ROOT(DESTDIR 模式,
# INSTALL_PREFIX=/ 即套件根)。工具鏈 PATH 前置 _toolchain。
run_component() {
    local name="$1"
    local script="$REPO_ROOT/builder/${name}.sh"
    [ -f "$script" ] || die "builder/${name}.sh 不存在"
    local build_dir="$BUILDS_ROOT/$name"
    rm -rf "$build_dir"; mkdir -p "$build_dir" "$STAGE_ROOT"
    log "[build] $name (log: _builds/$name.log)"
    # 不用 `( ... ) || { die }`:|| 左側語境會禁用 errexit(bash 規範 —
    # &&/|| 列表中除最後一項外不觸發 set -e),組件腳本的 set -e 會整個
    # 失效、失敗一路穿透(實例:xls configure 炸卻報「xls 完成」)。
    # 也不可直接接 rc=$?(頂層 set -e 會先殺掉 build.sh)— 顯式關閉外層
    # errexit 捕 rc;組件腳本自身都有 set -e,子 shell 內照樣生效。
    local t0="$SECONDS"
    set +e
    (
        cd "$build_dir"
        export PATH="$TOOLCHAIN_ROOT/bin:$PATH"
        export BUILD_OS="$ARCH_BASE" WORK_DIR BUILD_DIR="$build_dir" \
               OUTPUT_DIR="$STAGE_ROOT" SRC_DIR PATCHES_DIR ARCH ARCH_BASE \
               NPROC SHARED_EXT EXE INSTALL_PREFIX="/" STRIP \
               LIBS_ROOT TOOLCHAIN_ROOT STAGE_ROOT
        # Linux:shared libpython(python --enable-shared,Phase 3)的 consumer
        # (python3 本體、pytrellis/cocotb VPI)在此環境解析 stage lib — 與
        # 打包後 environment 的 LD_LIBRARY_PATH 契約一致(vvp/libvvp.so 先例)
        if [ "$ARCH_BASE" != "darwin" ]; then
            export LD_LIBRARY_PATH="$STAGE_ROOT/lib:${LD_LIBRARY_PATH:-}"
        fi
        source "$script"
    ) > "$BUILDS_ROOT/$name.log" 2>&1
    rc=$?
    set -e
    local elapsed=$((SECONDS - t0))
    if [ "$rc" -ne 0 ]; then
        tail -40 "$BUILDS_ROOT/$name.log" >&2
        die "component '$name' 建置失敗(${elapsed}s;詳見 _builds/$name.log)"
    fi
    step "$name 完成 (${elapsed}s)"
}

# prepare_src <name> — 複製 vendor 樹到 BUILD_DIR(維持 vendor 唯讀),
# 回傳副本路徑;組件腳本一律 cd "$(prepare_src <name>)" 後就地建置。
# -p 保留 mtime:autotools 時間戳錯亂會讓 make 重跑 autoconf(建置機可能沒有)。
prepare_src() {
    local name="$1"
    [ -d "$SRC_DIR/$name" ] || die "vendor/src/$name 不存在 — 先跑 tools/vendor.sh"
    rm -rf "$BUILD_DIR/$name"
    cp -Rp "$SRC_DIR/$name" "$BUILD_DIR/$name"
    echo "$BUILD_DIR/$name"
}

# 常用 cmake 前綴:cmake 4 拒絕舊 min-version 專案
cmake_old_ok() { cmake -DCMAKE_POLICY_VERSION_MINIMUM=3.5 "$@"; }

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

# --- 已建即跳過(SDL4;docs/self-improve-plan-v2.md)--------------------------------------
# marker = $STAGE_ROOT/share/eda/components.d/<name>,內容 = 指紋。指紋相同 = 上次成功建置以來
# builder/<name>.sh、builder/common.sh、components.tsv 的該列、來源的 MANIFEST pin、patches/<name>/、
# 以及所有 deps 的 marker 都沒變 → 跳過(暖重跑從「全量重編」變成「秒級」)。
# * 來源身分用 vendor/MANIFEST.txt 的該行(vendor.sh 抓取時寫入)— 容器內無 git,不用 git 物件;
#   手改 vendor/src 卻不更新 MANIFEST = 指紋不變 → 這種情況用 FORCE(契約:vendor 只經 vendor.sh 改)。
# * FORCE=1(全部)/ FORCE=<csv>(指定)/ tools/build.sh --force 一律重編。
# * 負控(2026-12-22):ONLY=bzip2 建一次 → 再跑 = [skip];對 builder/bzip2.sh 加一行註解 → 再跑必重編。
component_fingerprint() { # <name> → 一行指紋
    local name="$1" row srcs deps d s fp=""
    row="$(awk -F'\t' -v n="$name" '!/^#/ && $1==n {print $4 "\t" $5; exit}' "$REPO_ROOT/builder/components.tsv")"
    srcs="${row%%$'\t'*}"; deps="${row#*$'\t'}"
    [ "$srcs" = "-" ] && srcs=""
    [ "$deps" = "-" ] && deps=""
    fp="script=$(shasum -a 256 "$REPO_ROOT/builder/$name.sh" | cut -c1-16)"
    fp="$fp common=$(shasum -a 256 "$REPO_ROOT/builder/common.sh" | cut -c1-16)"
    fp="$fp row=$(printf '%s' "$row" | shasum -a 256 | cut -c1-16)"
    # 每個子雜湊都容錯(2026-12-22 --bless 首跑實證:在 build.sh 的 set -e + pipefail 下,
    # MANIFEST 查不到 / dep marker 還不存在 / 沒有 patches 的任一個 rc≠0 都讓指紋函式無聲死亡):
    # 缺件 = 以 "none" 入指紋(之後出現即改變指紋 → 重編),不讓指紋函式成為建置的失敗點。
    local IFS=,
    for s in $srcs; do
        fp="$fp src:$s=$({ grep -E "^$s[[:space:]]" "$REPO_ROOT/vendor/MANIFEST.txt" 2>/dev/null || echo none; } | shasum -a 256 | cut -c1-16)"
    done
    unset IFS
    fp="$fp patches=$({ cat "$REPO_ROOT"/patches/$name/*.patch 2>/dev/null || true; } | shasum -a 256 | cut -c1-16)"
    local IFS=,
    for d in $deps; do
        fp="$fp dep:$d=$({ cat "$STAGE_ROOT/share/eda/components.d/$d" 2>/dev/null || echo none; } | shasum -a 256 | cut -c1-16)"
    done
    unset IFS
    printf '%s\n' "$fp"
}

component_forced() { # <name> → 0 = 要重編
    case ",${FORCE:-0}," in *",$1,"*) return 0 ;; esac
    [ "${FORCE:-0}" = "1" ]
}

run_component() {
    local name="$1"
    local script="$REPO_ROOT/builder/${name}.sh"
    [ -f "$script" ] || die "builder/${name}.sh 不存在"
    local build_dir="$BUILDS_ROOT/$name"
    local marker="$STAGE_ROOT/share/eda/components.d/$name" fp
    mkdir -p "$STAGE_ROOT/share/eda/components.d"
    if ! component_forced "$name" && [ -f "$marker" ]; then
        fp="$(component_fingerprint "$name")"
        if [ "$(cat "$marker")" = "$fp" ]; then
            step "[skip] $name(指紋相同:builder / common.sh / tsv 列 / 來源 pin / patches / deps 未變;FORCE=1 重編)"
            return 0
        fi
    fi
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
    component_fingerprint "$name" > "$marker"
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

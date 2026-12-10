#!/usr/bin/env bash
# vendor.sh — localize ALL dependency sources into vendor/src/
#
# Run this on a NETWORKED machine. The produced tree (plus this whole repo)
# is then fully self-contained: tools/build.sh never touches the network.
#
# - git-based components: shallow clone at a pinned tag/commit, then strip .git
# - tarball-based components: download release tarballs (autotools ones ship a
#   pre-generated ./configure so the offline machine needs NO autoconf)
# - boost is slimmed (doc/status/tests/tools removed) to keep the repo sane
#
# Everything recorded in vendor/MANIFEST.txt.
set -euo pipefail
cd "$(dirname "$0")/.."

V="vendor/src"
TARBALLS="vendor/tarballs"
mkdir -p "$V" "$TARBALLS"
MANIFEST="vendor/MANIFEST.txt"
: > "$MANIFEST"
log() { printf '==> %s\n' "$*"; }

fetch_git() { # name url ref
    local name="$1" url="$2" ref="$3"
    log "[git] $name @ $ref"
    rm -rf "$V/$name"
    git clone --depth 1 --branch "$ref" --recurse-submodules --shallow-submodules \
        --jobs 8 "$url" "$V/$name" 2>&1 | sed 's/^/    /' || {
        # fallback: ref may be a branch/commit not reachable with --branch
        git clone --depth 1 --recurse-submodules --shallow-submodules \
            --jobs 8 "$url" "$V/$name" 2>&1 | sed 's/^/    /'
        git -C "$V/$name" checkout --detach "$ref" 2>&1 | sed 's/^/    /'
    }
    local rev; rev="$(git -C "$V/$name" rev-parse HEAD)"
    rm -rf "$V/$name/.git"
    find "$V/$name" -name .git -type d -exec rm -rf {} + 2>/dev/null || true
    echo "$name  git  $url  $ref  ($rev)" >> "$MANIFEST"
}

# fetch_git_plain — 不遞迴子模組的 git vendor(子模組另行以獨立 component 抓取)。
# 用於 openroad:其 src/sta(OpenSTA)與 third-party/abc 各自 vendor,
# slang-elab 子模組(slang 綜合前端)整個跳過 — 綜合由 yosys 提供。
# pin 可以是 branch/tag/commit-sha:先試 --branch,sha 不在 refs 時改以
# `git fetch --depth 1 origin <sha>`(GitHub 支援 reachable-sha fetch)取回。
fetch_git_plain() { # name url ref
    local name="$1" url="$2" ref="$3"
    log "[git-plain] $name @ $ref"
    rm -rf "$V/$name"
    git clone --depth 1 --branch "$ref" --jobs 8 "$url" "$V/$name" 2>&1 | sed 's/^/    /' || {
        rm -rf "$V/$name"; mkdir -p "$V/$name"
        git -C "$V/$name" init -q
        git -C "$V/$name" remote add origin "$url"
        git -C "$V/$name" fetch --depth 1 origin "$ref" 2>&1 | sed 's/^/    /'
        git -C "$V/$name" checkout --detach FETCH_HEAD 2>&1 | sed 's/^/    /'
    }
    local rev; rev="$(git -C "$V/$name" rev-parse HEAD)"
    rm -rf "$V/$name/.git"
    echo "$name  git  $url  $ref  ($rev)" >> "$MANIFEST"
}

fetch_tar() { # name url
    local name="$1" url="$2"
    log "[tar] $name"
    local f="$TARBALLS/$(basename "$url")"
    rm -f "$f"
    curl -sSL --retry 3 -o "$f" "$url"
    rm -rf "$V/$name" && mkdir -p "$V/$name"
    case "$f" in
        *.tar.bz2) tar -xjf "$f" -C "$V/$name" --strip-components=1 ;;
        *.tar.xz) tar -xJf "$f" -C "$V/$name" --strip-components=1 ;;
        *.tar.gz|*.tgz) tar -xzf "$f" -C "$V/$name" --strip-components=1 ;;
        *) echo "unknown archive: $f"; exit 1 ;;
    esac
    echo "$name  tar  $url" >> "$MANIFEST"
}

# ---------------- build-bootstrapping tools (needed on offline machine) ------
fetch_tar m4         https://ftp.gnu.org/gnu/m4/m4-1.4.19.tar.gz
fetch_tar autoconf   https://ftp.gnu.org/gnu/autoconf/autoconf-2.72.tar.gz
fetch_tar automake   https://ftp.gnu.org/gnu/automake/automake-1.17.tar.gz
fetch_tar libtool    https://ftp.gnu.org/gnu/libtool/libtool-2.5.4.tar.gz
fetch_tar bison      https://ftp.gnu.org/gnu/bison/bison-3.8.2.tar.gz
fetch_tar flex       https://github.com/westes/flex/releases/download/v2.6.4/flex-2.6.4.tar.gz
fetch_tar gperf      https://ftp.gnu.org/gnu/gperf/gperf-3.1.tar.gz
fetch_tar help2man   https://ftp.gnu.org/gnu/help2man/help2man-1.43.3.tar.gz
fetch_tar pkgconfig  https://distfiles.ariadne.space/pkgconf/pkgconf-1.9.5.tar.xz

# ---------------- core libraries ---------------------------------------------
fetch_tar zlib       https://github.com/madler/zlib/releases/download/v1.3.2/zlib-1.3.2.tar.gz
fetch_tar readline   https://ftp.gnu.org/gnu/readline/readline-8.3.tar.gz
fetch_tar libusb     https://github.com/libusb/libusb/releases/download/v1.0.30/libusb-1.0.30.tar.bz2
fetch_tar libftdi    https://www.intra2net.com/en/developer/libftdi/download/libftdi1-1.5.tar.bz2
fetch_tar eigen      https://gitlab.com/libeigen/eigen/-/archive/3.4.0/eigen-3.4.0.tar.gz

# ---------------- boost -------------------------------------------------------
# 用官方 self-contained release tarball(b2-nodocs):superproject 的 submodule
# shallow checkout 無法可靠 pin 到 release 對應 commit,官方 tarball 才是一致快照。
fetch_tar boost       https://github.com/boostorg/boost/releases/download/boost-1.92.0/boost-1.92.0-b2-nodocs.tar.xz

# ---------------- EDA tools ---------------------------------------------------
fetch_git yosys            https://github.com/YosysHQ/yosys           yosys-0.44
# nextpnr:icestorm 用 main 時,chipdb.py 的 FILTERIN 等新欄位只有 nextpnr main
# 吃得到(pin 0.11.1 會 KeyError FILTERIN)
fetch_git nextpnr          https://github.com/YosysHQ/nextpnr         main
fetch_git icestorm         https://github.com/YosysHQ/icestorm        main
fetch_git verilator        https://github.com/verilator/verilator     v5.054
fetch_git iverilog         https://github.com/steveicarus/iverilog    v13_0
fetch_git openfpgaloader   https://github.com/trabucayre/openFPGALoader v1.2.0

# ---------------- PnR(STA/OpenROAD)鏈 --------------------------------------
# tcl/swig/pcre2/spdlog:OpenROAD 與 OpenSTA 的建置依賴(離線機無 tcl-dev/swig)
fetch_tar tcl        https://prdownloads.sourceforge.net/tcl/tcl8.6.15-src.tar.gz
fetch_tar pcre2      https://github.com/PCRE2Project/pcre2/releases/download/pcre2-10.45/pcre2-10.45.tar.gz
fetch_tar swig       https://github.com/swig/swig/archive/refs/tags/v4.3.0.tar.gz
fetch_tar spdlog     https://github.com/gabime/spdlog/archive/refs/tags/v1.15.3.tar.gz
# lemon:官方站(lemon.cs.elte.hu)下載不穩,用 OpenROAD Bazel BCR 所 pin 的 mirror
fetch_tar lemon      https://github.com/QuantamHD/lemon/archive/refs/tags/1.3.1.tar.gz
# or-tools 依賴鏈(pin 與 OpenROAD 26Q4 DependencyInstaller 一致)
fetch_tar abseil     https://github.com/abseil/abseil-cpp/archive/refs/tags/20250512.0.tar.gz
fetch_tar yaml-cpp   https://github.com/jbeder/yaml-cpp/archive/refs/tags/0.8.0.tar.gz
fetch_git protobuf   https://github.com/protocolbuffers/protobuf  v31.1
fetch_git re2        https://github.com/google/re2                2024-07-02
fetch_git ortools    https://github.com/google/or-tools           v9.14
# CUDD(OpenSTA 的 BDD 引擎;OpenROAD fork,cudd-3.0.0 需要 autoreconf)
fetch_git cudd       https://github.com/The-OpenROAD-Project/cudd 3.0.0
# OpenSTA = OpenROAD 26Q4 src/sta 子模組的確切 pin(ABI 相容保證)
fetch_git_plain opensta https://github.com/The-OpenROAD-Project/OpenSTA e983e15b2cb346badf8f23725fd3914d25312c44
# slim:回歸測試資料(test/ 佔 ~250M;BUILD_TESTS=OFF 建置不需要)
rm -rf "$V/opensta/test" "$V/opensta/util/test"
# OpenROAD 本體(不遞迴子模組)+ 其 abc fork 子模組
fetch_git_plain openroad-abc https://github.com/The-OpenROAD-Project/abc d527cfab4ad731b767ea0a2be2021d920d3afece
fetch_git_plain openroad    https://github.com/The-OpenROAD-Project/OpenROAD 26Q4
# slim openroad:回歸測試資料與 doc 不進 repo(建置 ENABLE_TESTS=OFF 不需要;
# 測試 CMakeLists/tcl/py 保留 — or_integration_tests 在 configure 期僅檢查腳本存在)
find "$V/openroad/test" -mindepth 1 ! -name CMakeLists.txt ! -name '*.tcl' ! -name '*.py' ! -type d -delete
find "$V/openroad/test" -mindepth 1 -type d -empty -delete
find "$V/openroad/src" -path "*/test/*" ! -name CMakeLists.txt ! -name '*.tcl' ! -name '*.py' ! -type d -delete
find "$V/openroad/src" -path "*/test/*" -type d -empty -delete
rm -rf "$V/openroad/docs"
# protobuf:tests 關閉,googletest 子模組(僅測試用)不進 repo
rm -rf "$V/protobuf/third_party/googletest"

log "MANIFEST:"
cat "$MANIFEST"
log "du -sh per component:"
du -sh "$V"/* | sort -rh | head -20
log "done."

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
if [ -n "${VENDOR_FORCE:-}" ]; then
    : > "$MANIFEST"
fi
log() { printf '==> %s\n' "$*"; }

# manifest_add — 同一行不重複記錄(重抓/重跑 vendor.sh 不會累積重複條目;
# 曾發生 cmake/boringssl 各被 append 兩次的情況)
manifest_add() {
    grep -qxF "$1" "$MANIFEST" 2>/dev/null || echo "$1" >> "$MANIFEST"
}

# skip-existing:預設只補抓 vendor/src 尚缺的來源(MANIFEST 既有記錄保留);
# VENDOR_FORCE=1 全部重抓。新增 Phase 2 來源時不必重抓 Phase 1 的幾 GB。
skip_existing() { # name
    local name="$1"
    if [ -z "${VENDOR_FORCE:-}" ] && [ -d "$V/$name" ] && [ -n "$(ls -A "$V/$name" 2>/dev/null)" ]; then
        log "[skip] $name(已存在;VENDOR_FORCE=1 重抓)"
        return 0
    fi
    return 1
}

fetch_git() { # name url ref
    local name="$1" url="$2" ref="$3"
    if skip_existing "$name"; then return 0; fi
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
    manifest_add "$name  git  $url  $ref  ($rev)"
}

# fetch_git_plain — 不遞迴子模組的 git vendor(子模組另行以獨立 component 抓取)。
# 用於 openroad:其 src/sta(OpenSTA)與 third-party/abc 各自 vendor,
# slang-elab 子模組(slang 綜合前端)整個跳過 — 綜合由 yosys 提供。
# pin 可以是 branch/tag/commit-sha:先試 --branch,sha 不在 refs 時改以
# `git fetch --depth 1 origin <sha>`(GitHub 支援 reachable-sha fetch)取回。
fetch_git_plain() { # name url ref
    local name="$1" url="$2" ref="$3"
    if skip_existing "$name"; then return 0; fi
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
    manifest_add "$name  git  $url  $ref  ($rev)"
}

fetch_tar() { # name url
    local name="$1" url="$2"
    if skip_existing "$name"; then return 0; fi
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
    manifest_add "$name  tar  $url"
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
# cmake:bundle(上游 openroad CMakeLists 帶 cmake_policy(SET CMP0144 NEW),
# 需 cmake ≥ 3.27;裸機 host 版本不可控 — Ubuntu 22.04 內建 3.22 → configure
# 直接 fatal "Policy CMP0144 is not known")。bundle 4.x 與 macOS brew 行為
# 統一,cmake_old_ok 的 CMAKE_POLICY_VERSION_MINIMUM 赦免旗標兩平台才有一致
# 語意;builder/cmake.sh 以 host 編譯器 bootstrap 自舉,離線機只要 make+gcc
fetch_tar cmake       https://github.com/Kitware/CMake/releases/download/v4.5.1/cmake-4.5.1.tar.gz
# slim cmake:Tests/ 是建好後 ctest 用的(bootstrap 不參照)、Auxiliary 是編輯器
# 語法高亮、Misc 是 bash-completion 等雜項 — 均與建置無關。Help/(文檔 rst)
# 保守保留:--help 體系建置期從 rst 生成,不賭
rm -rf "$V/cmake/Tests" "$V/cmake/Auxiliary" "$V/cmake/Misc"

# ---------------- core libraries ---------------------------------------------
fetch_tar zlib       https://github.com/madler/zlib/releases/download/v1.3.2/zlib-1.3.2.tar.gz
# bzip2:or-tools 兩處硬性 find_package(BZip2)(system_deps.cmake + 安裝版
# ortoolsConfig.cmake 的 find_dependency)— 裸離線 Linux 無 libbz2-dev 直接爆;
# vendored 靜態 libbz2.a 讓 openroad 靜態連結、免 runtime 依賴(builder/bzip2.sh)
fetch_tar bzip2      https://sourceware.org/pub/bzip2/bzip2-1.0.8.tar.gz
# expat:klayout 官方 manylinux wheel 的核心 .so 全部 DT_NEEDED libexpat.so.1
# (libz/libstdc++ 映像必備,expat 不在 — manylinux 白名單不捆 expat;darwin
# wheel 吃 macOS 內建 /usr/lib/libexpat.1.dylib)。Linux 建 shared .so.1 進
# stage/lib(LD_LIBRARY_PATH 收斂)、static 進 _libs/expat(未來 B5 從源建
# klayout CLI 的依賴;builder/expat.sh)
fetch_tar expat      https://github.com/libexpat/libexpat/releases/download/R_2_11_0/expat-2.11.0.tar.gz
# slim bzip2:manual/sample/win 專屬檔不進 repo(建置只需 .c/.h + Makefile)。
# words0-3 是 Makefile 的建置依賴(各 .o 規則開頭 @cat words*)→ 必須保留
rm -rf "$V/bzip2/manual.ps" "$V/bzip2/manual.pdf" "$V/bzip2/manual.html" \
       "$V/bzip2/manual.xml" "$V/bzip2/bzip2.txt" "$V/bzip2/sample1.bz2" \
       "$V/bzip2/sample2.bz2" "$V/bzip2/sample3.bz2" "$V/bzip2/sample1.ref" \
       "$V/bzip2/sample2.ref" "$V/bzip2/sample3.ref" "$V/bzip2/dlltest.c" \
       "$V/bzip2/dlltest.dsp" "$V/bzip2/libbz2.dsp" "$V/bzip2/libbz2.def" \
       "$V/bzip2/makefile.msc" "$V/bzip2/Makefile-libbz2_so" "$V/bzip2/bz-*" \
       "$V/bzip2/bzip.css" "$V/bzip2/xmlproc.sh" "$V/bzip2/format.pl" \
       "$V/bzip2/entities.xml" "$V/bzip2/README.XML.STUFF" "$V/bzip2/unzcrash.c" \
       "$V/bzip2/mk251.c" "$V/bzip2/spewG.c"
fetch_tar readline   https://ftp.gnu.org/gnu/readline/readline-8.3.tar.gz
fetch_tar libusb     https://github.com/libusb/libusb/releases/download/v1.0.30/libusb-1.0.30.tar.bz2
fetch_tar libftdi    https://www.intra2net.com/en/developer/libftdi/download/libftdi1-1.5.tar.bz2
fetch_tar eigen      https://gitlab.com/libeigen/eigen/-/archive/3.4.0/eigen-3.4.0.tar.gz
# fftw(靜態 → _libs/fftw;ngspice `fft` 指令的後端):官方 ADB verifier image 的 ngspice 連
# libfftw3,suite 無 FFTW 時 `fft` 走內建實作、矩形窗下的頻譜行為不同(頻譜檢查不可比)。
# 授權 GPL-2.0-or-later;ngspice 為 BSD/GPL 雙授權 → 靜態連結後的 ngspice binary 以 GPL 面發佈
fetch_tar fftw       https://www.fftw.org/fftw-3.3.11.tar.gz

# ---------------- boost -------------------------------------------------------
# 用官方 self-contained release tarball(b2-nodocs):superproject 的 submodule
# shallow checkout 無法可靠 pin 到 release 對應 commit,官方 tarball 才是一致快照。
fetch_tar boost       https://github.com/boostorg/boost/releases/download/boost-1.92.0/boost-1.92.0-b2-nodocs.tar.xz

# ---------------- EDA tools ---------------------------------------------------
# yosys v0.71:內建 sv-elab(read_slang;slang 核心 v12.1)— Ibex 的套件限定型別
# 只有這條前端吃得下(0.44 的建置法與根因見 docs/sv-frontend.md)。tag 慣例自 0.45
# 起改 `v0.x`;sby/eqy/mcy 同 tag 鎖步(鐵則 E)
fetch_git yosys            https://github.com/YosysHQ/yosys           v0.71
# slim yosys v0.71(⚠️ root tests/ 不可刪 — regression.sh 的 yosys/* 上游回歸以它為來源,
# 0.44 時代即保留;examples/ 同理 — tests/select/no_warn_prefixed_arg_memb.ys 引用
# ../../examples/igloo2/example.v,刪了會炸(2026-12-13 實證)。slang core 的
# tests/docs/bindings/pyslang 對應 SLANG_INCLUDE_TESTS/DOCS/PYLIB 預設 OFF、TOOLS 由
# builder 顯式關閉;fork 樹只出 src/*.cc 與 third_party/hashlib 標頭 — third_party/{fmt,slang}
# 是 fork standalone CMake 的消費品,yosys 的 slang core 來自 libs/slang)
rm -rf "$V/yosys/libs/slang/tests" "$V/yosys/libs/slang/docs" "$V/yosys/libs/slang/bindings" \
       "$V/yosys/libs/slang/pyslang" "$V/yosys/libs/slang/examples"
rm -rf "$V/yosys/frontends/slang/lib/third_party/slang" \
       "$V/yosys/frontends/slang/lib/third_party/fmt" \
       "$V/yosys/frontends/slang/lib/tests" "$V/yosys/frontends/slang/lib/docs"
# slim tests/sim 的 .vcd replay 測試(5 檔):v0.71 的 sim -r 讀 **.vcd** 會經 SPAWN 呼叫
# 外部 `vcd2fst`(gtkwave 工具,本套件不帶;kernel/fstdata.cc 硬寫 shell-out)→ 必炸
# (2026-12-13 兩平台實證;sim suite 其餘 20+ 例涵蓋 sim pass,replay .fst 的不受影響)
rm -f "$V/yosys/tests/sim/undriven_replay.ys" "$V/yosys/tests/sim/undriven_replay_nocheck.ys" \
      "$V/yosys/tests/sim/undriven_replay_warn.ys" \
      "$V/yosys/tests/sim/assume_x_first_step.ys" "$V/yosys/tests/sim/vcd_var_reference_whitespace.ys"
# nextpnr:icestorm 用 main 時,chipdb.py 的 FILTERIN 等新欄位只有 nextpnr main
# 吃得到(pin 0.11.1 會 KeyError FILTERIN)
fetch_git nextpnr          https://github.com/YosysHQ/nextpnr         main
fetch_git icestorm         https://github.com/YosysHQ/icestorm        main
# slim icestorm:docs(icebox/icefuzz 保留 — icebox 進套件、icefuzz timings 是
# chipdb 生成與 regression 輸入)
rm -rf "$V/icestorm/docs"
fetch_git verilator        https://github.com/verilator/verilator     v5.054
fetch_git iverilog         https://github.com/steveicarus/iverilog    v13_0
# ngspice:SPICE 電路模擬(autotools 附 pre-generated configure;downloads.
# sourceforge 直連避免 fetch_tar 的 basename 吃到 sourceforge /download 後綴)
fetch_tar ngspice          https://downloads.sourceforge.net/project/ngspice/ng-spice-rework/47/ngspice-47.tar.gz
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
# ortools:不 slim(⚠️ examples 不可刪 — 頂層 CMakeLists.txt :477-483 無條件
# add_subdirectory(examples/...),刪了 configure 直接炸 — Linux 全淨樹實證 2026-12-12;
# testdata 同屬 examples 樹,曾嘗試刪但與 committed 樹衝突(audit tracked/disk parity)，
# 已於 2026-12-13 拔規則)
# CUDD(OpenSTA 的 BDD 引擎;OpenROAD fork,cudd-3.0.0 需要 autoreconf)
fetch_git cudd       https://github.com/The-OpenROAD-Project/cudd 3.0.0
# OpenSTA = OpenROAD 26Q4 src/sta 子模組的確切 pin(ABI 相容保證)
fetch_git_plain opensta https://github.com/The-OpenROAD-Project/OpenSTA e983e15b2cb346badf8f23725fd3914d25312c44
# slim:回歸測試資料與 examples(test/ 原佔 ~250M;BUILD_TESTS=OFF 建置不需要)
rm -rf "$V/opensta/test" "$V/opensta/util/test" "$V/opensta/examples"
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
# slim:B1 — src/*/doc 與 src/*/examples(CMakeLists/.qrc 零引用)+ stt pdr 論文
# PDF;-depth 讓子目錄先刪,避免 find 遍歷已移除目錄報錯
find "$V/openroad/src" -depth -type d \( -name doc -o -name examples \) -exec rm -rf {} + 2>/dev/null || true
rm -rf "$V/openroad/src/stt/src/pdr/papers"
# protobuf:tests 關閉,googletest 子模組(僅測試用)不進 repo
rm -rf "$V/protobuf/third_party/googletest"

# ============ Phase 2:python runtime + formal/ECP5 =========================

# ---------------- 套件內 python runtime(建置序列第一個組件)----------------
fetch_tar cpython     https://www.python.org/ftp/python/3.12.16/Python-3.12.16.tar.xz
# sqlite amalgamation:CPython 的 _sqlite3 模組(sby 的 status db 需要)
fetch_tar sqlite      https://www.sqlite.org/2024/sqlite-autoconf-3460100.tar.gz

# ---------------- 建置期工具(meson/ninja:bitwuzla 用;由套件 python 執行)--
fetch_tar meson       https://pypi.io/packages/source/m/meson/meson-1.9.2.tar.gz
fetch_tar ninja       https://github.com/ninja-build/ninja/archive/refs/tags/v1.12.1.tar.gz

# ---------------- 靜態庫(libffi: yosys plugins + cpython ctypes;gmp: yices/bitwuzla)
fetch_git libffi      https://github.com/libffi/libffi              v3.5.2
fetch_tar gmp         https://ftp.gnu.org/gnu/gmp/gmp-6.3.0.tar.xz
# mpfr:bitwuzla 0.9.1 要求 >=4.2.1(依 gmp)
fetch_tar mpfr        https://ftp.gnu.org/gnu/mpfr/mpfr-4.2.2.tar.xz

# ---------------- SAT/SMT solvers -------------------------------------------
# CaDiCaL rel-2.1.2 = bitwuzla 0.9.1 wrap 的 pin(同一份原始碼 boolector 亦用;
# bitwuzla wrap 的修正以 overlay 檔在 builder/cadical.sh 套用)
fetch_git cadical     https://github.com/arminbiere/cadical         rel-2.1.2
fetch_git btor2tools  https://github.com/Boolector/btor2tools       1.0.4
fetch_git boolector   https://github.com/Boolector/boolector        3.2.4
fetch_git bitwuzla    https://github.com/bitwuzla/bitwuzla          0.9.1
# symfpu(bitwuzla wrap-git pin 的確切 commit;header-only 浮點參考實作)
fetch_git_plain symfpu https://github.com/martin-cs/symfpu          40bdec00e99f8ea1b96c3dac0a05eed11c541639
fetch_git yices       https://github.com/SRI-CSL/yices2             yices-2.8.0
fetch_git z3          https://github.com/Z3Prover/z3                z3-5.5.0
# z3 slim:examples/doc 不進 repo(建置不開 examples)
rm -rf "$V/z3/examples" "$V/z3/doc"

# ---------------- 形式驗證前端(python)--------------------------------------
# sby/eqy/mcy 與 yosys 同步 tag:pin v0.71 與本 repo 的 yosys 一致(上游自 0.45 起
# tag 慣例改 `v0.x`,四 repo 同步)
fetch_git sby         https://github.com/YosysHQ/sby                v0.71
# slim sby tests:regression/jobserver_timeout.{sh,sby} 硬性依賴 GNU coreutils 的
# `timeout`(darwin 裸機沒有;v0.71 起新增,regression.sh 的 sby/upstream-tests 會踩)。
# 兩平台 suite 集合一致性優先於單一 timeout 測試 — 刪(2026-12-13 darwin 實證
# `env: timeout: No such file or directory` → make test Error 127)
rm -f "$V/sby/tests/regression/jobserver_timeout.sh" "$V/sby/tests/regression/jobserver_timeout.sby"
fetch_git eqy         https://github.com/YosysHQ/eqy                v0.71
fetch_git mcy         https://github.com/YosysHQ/mcy                v0.71
# slim mcy:gui(Qt GUI,builder/mcy.sh 不裝)與 docs(examples 保留 — mcy suite 用)
rm -rf "$V/mcy/gui" "$V/mcy/docs"

# ---------------- ECP5(prjtrellis + nextpnr 第二 arch)---------------------
# fetch_git(遞迴子模組):database 子模組(prjtrellis-database)隨 pin 一併取回
fetch_git prjtrellis  https://github.com/YosysHQ/prjtrellis         main

# ---------------- python HDL 純 python 套件(進套件 site-packages)---------
# amaranth 0.6.0 依賴:jschon、pyvcd(<0.5)、Jinja2(~=3.0);
# Jinja2 → MarkupSafe(C speedup 為可選,sdist 純 python fallback 即可用)
# rfc3986 = jschon 依賴。全部 pure-python,安裝 = 複製進 site-packages(builder/pypkgs.sh)
fetch_tar amaranth    https://pypi.io/packages/source/a/amaranth/amaranth-0.6.0.tar.gz
fetch_tar jschon      https://pypi.io/packages/source/j/jschon/jschon-0.11.1.tar.gz
fetch_tar rfc3986     https://pypi.io/packages/source/r/rfc3986/rfc3986-2.0.0.tar.gz
fetch_tar pyvcd       https://pypi.io/packages/source/p/pyvcd/pyvcd-0.4.2.tar.gz
fetch_tar jinja2      https://pypi.io/packages/source/j/jinja2/jinja2-3.1.6.tar.gz
fetch_tar markupsafe  https://pypi.io/packages/source/m/markupsafe/markupsafe-3.0.4.tar.gz
# click:mcy 的 CLI 依賴(mcy-dash 的 flask 屬 GUI,不進套件)
fetch_tar click       https://pypi.io/packages/source/c/click/click-8.5.1.tar.gz
fetch_git migen       https://github.com/m-labs/migen               e19524c963a8342952840983047557707fbe0b6a

# ---------------- Phase 3:cocotb + fusesoc 生態 ----------------------------
# cocotb:上游所有版本都無 manylinux aarch64 wheel → sdist 原地編譯(setuptools);
#   pin 1.9.2(經典 MODULE/TOPLEVEL env 驅動 flow;2.x 改走 scikit-build-core
#   需 cmake,離線面成本高)。runtime 依賴僅 find_libpython。
fetch_tar cocotb         https://pypi.io/packages/source/c/cocotb/cocotb-1.9.2.tar.gz
fetch_tar find_libpython https://pypi.io/packages/source/f/find_libpython/find_libpython-0.5.1.tar.gz
# ---- E4 variant 腳手架(CVDP pin;docs/cvdp-plan-v1.md §3)------------------
# cocotb 2.0.1 + pytest 8.3.2:只裝到 _variants/cocotb2(PYTHONPATH 前綴切換,
# 不進 stage/pack;§3.3 多版本並存 = 鑑別腳手架,消解即拆)。裝法 = 無 pip:
# setuptools.build_meta 建 wheel → zipfile 解壓(builder/cocotb2-variant.sh)。
# cocotb 2.0.1 pin 一併抓起來(上游註記「2.x 改 scikit-build-core」已過時:
# 2.0.1 回到 setuptools backend,實際 pyproject 可離線建)。
fetch_tar cocotb2        https://pypi.io/packages/source/c/cocotb/cocotb-2.0.1.tar.gz
fetch_tar pytest         https://pypi.io/packages/source/p/pytest/pytest-8.3.2.tar.gz
# iniconfig 1.1.1 / pluggy 1.5.0(pytest-dev 家族)的 setup.py 都走
# use_scm_version → setuptools-scm 必須先進 variant(依賴 = packaging +
# setuptools,裝序見 builder/cocotb2-variant.sh;iniconfig 不取 2.0.0+ 是因為
# hatchling+hatch-vcs 依賴樹不進 scaffold)
fetch_tar setuptools_scm https://pypi.io/packages/source/s/setuptools_scm/setuptools_scm-8.1.0.tar.gz
fetch_tar iniconfig      https://pypi.io/packages/source/i/iniconfig/iniconfig-1.1.1.tar.gz
fetch_tar pluggy         https://pypi.io/packages/source/p/pluggy/pluggy-1.5.0.tar.gz
# packaging 24.1 = flit_core backend → flit_core 一併 vendor(純 python、零依賴)
fetch_tar flit_core      https://pypi.io/packages/source/f/flit_core/flit_core-3.9.0.tar.gz
fetch_tar packaging      https://pypi.io/packages/source/p/packaging/packaging-24.1.tar.gz
# setuptools:cocotb setup.py 建置工具。pin 79.x — setup.py install 自
# setuptools 80 起被移除,離線 legacy 建置需要它;免 pip
fetch_tar setuptools     https://pypi.io/packages/source/s/setuptools/setuptools-79.0.1.tar.gz
# fusesoc 2.1 依賴鏈(純 python;刻意不升 2.4 — pydantic/pydantic-core 依賴過重):
#   fusesoc → edalize(僅需 Jinja2,已 vendor)/pyparsing/pyyaml/simplesat
#   simplesat → attrs/okonomiyaki/six(okonomiyaki base 零依賴,extras 不裝)
fetch_tar fusesoc        https://pypi.io/packages/source/f/fusesoc/fusesoc-2.1.tar.gz
fetch_tar edalize        https://pypi.io/packages/source/e/edalize/edalize-0.4.1.tar.gz
# simplesat 0.9.x:fusesoc 允許 >=0.8.0;0.8.0 用 attrs 已移除的 convert kwarg,
# 對現代 attrs(19.2+ 移除)必炸 → pin 0.9.2
fetch_tar simplesat      https://pypi.io/packages/source/s/simplesat/simplesat-0.9.2.tar.gz
fetch_tar okonomiyaki    https://pypi.io/packages/source/o/okonomiyaki/okonomiyaki-3.0.0.tar.gz
fetch_tar attrs          https://pypi.io/packages/source/a/attrs/attrs-26.1.0.tar.gz
fetch_tar six            https://pypi.io/packages/source/s/six/six-1.17.0.tar.gz
fetch_tar pyparsing      https://pypi.io/packages/source/p/pyparsing/pyparsing-3.3.3.tar.gz
fetch_tar pyyaml         https://pypi.io/packages/source/p/pyyaml/pyyaml-6.0.4.tar.gz

# ---------------- Phase 4:真設計基線(最小開源 CPU)--------------------------
# SERV:bit-serial RV32E CPU(~2.1kGE,世界最小 RISC-V,多次 tapeout 實績),
# 作為全工具鏈(synth/ECP5/STA/P&R/cocotb/formal)的真設計基線。
# 作者 = FuseSoC 作者,ISC 授權;pin 最新 tag。
fetch_git serv           https://github.com/olofk/serv 1.4.0
# slim serv:上游 verif 驗證環境(本 repo 的 SERV fixtures 是 tests/serv/ 快照,
# 含 2 個 fixture-only patch — 見 tests/serv/README.md;verif 零引用)
rm -rf "$V/serv/verif"

# ---------------- Phase 5:XLS(Google HLS:DSLX spec → IR → Verilog)---------
# pin = v0.0.0-10303-gf677ff3a8:最後一批「*.proto 尚未遷到 edition 2024」的週發
# 之一(10303 乾淨;10402 之後上游開始 edition 2024 遷移)。protoc 31.1(現行
# vendored)最高支援 edition 2023 — 遷移後的版本需要 protobuf ≥ 33,會強迫重編
# protobuf→or-tools→openroad 整條鏈,故 pin 在遷移前。上游 Bazel-only(MODULE.bazel),
# 離線建置走自產 CMake:tools/gen_xls_cmake.py 解析 BUILD 產生 builder/xls-cmake/。
fetch_git xls            https://github.com/google/xls v0.0.0-10303-gf677ff3a8
# slim:核心流程(ir_converter_main/opt_main/codegen_main)閉包外的目錄不進 repo
# (docs_src 是 mkdocs 文檔來源;fuzzer/contrib/modules/noc/examples/experimental/
#  visualization 與建置無關;各 testdata 只餵 bazel 測試)
rm -rf "$V/xls/docs_src" "$V/xls/fuzzer" "$V/xls/contrib" "$V/xls/modules" \
       "$V/xls/noc" "$V/xls/examples" "$V/xls/experimental" "$V/xls/visualization"
find "$V/xls" -type d -name testdata -exec rm -rf {} + 2>/dev/null || true
# 上游 .gitignore 會吞「磁碟有、git add 漏」的檔案(xls 吞 bazel-bin 測試產物、
# numpy 吞 clip.h/lapack_lite patch 等建置必需檔)→ git archive 出的樹缺檔、
# 離線建置炸(見 docs/pitfalls.md「gitignore-swallow」)。全樹統一在檔尾掃掉
# (含此處 xls);B0 起主樹已無任何 tracked .gitignore。
# cppitertools:header-only 迭代工具(enumerate 等;xls/ir 數處使用)
fetch_tar cppitertools   https://github.com/ryanhaining/cppitertools/archive/refs/tags/v2.2.tar.gz
# googleapis:XLS proto 只 import 一個外部檔 google/api/field_behavior.proto
# (欄位行為註記;duration/timestamp 是 protobuf well-known types 不需要)。
# pin googleapis 單 commit 的該檔案原始內容。
GA_SHA=a6f4580d494b12461aa1b9190cac8eefe8a3fd22
mkdir -p "$V/googleapis/google/api"
curl -sSL --retry 3 -o "$V/googleapis/google/api/field_behavior.proto" \
    "https://raw.githubusercontent.com/googleapis/googleapis/$GA_SHA/google/api/field_behavior.proto"
manifest_add "googleapis  raw  https://raw.githubusercontent.com/googleapis/googleapis/$GA_SHA/google/api/field_behavior.proto"
# XLS 建置期產生器(delay/area lookup .cc 生成)跑上游 python 腳本:需要 absl-py
# (上游 MODULE pin 2.1.0)與 python-protobuf runtime(6.31.1 = protoc 31.1 同版本
# 家族;python 套件自 30.x 起 major 跳 6。pb2 由 stage protoc --python_out 產生)。
# 兩者皆純 python,走 pypkgs 複製式安裝(protobuf 以
# PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION=python 跑,免 upb C ext)
fetch_tar absl-py        https://pypi.io/packages/source/a/absl-py/absl-py-2.1.0.tar.gz
fetch_tar pyprotobuf     https://pypi.io/packages/source/p/protobuf/protobuf-6.31.1.tar.gz
# numpy:estimator_model.py 載入 data-driven op model 時即跑曲線擬合(np.array/nnls
# 等)→ 建置期需要真 numpy。1.26.4 = 最後的 setup.py sdist(numpy.distutils 自帶,
# 免外部 BLAS/lapack;C extension 不 link libpython,離線可建)。scipy 不 vendor —
# 只用 optimize.nnls,由 tools/xls_pyshim 純 python Lawson-Hanson 替身供應
fetch_tar numpy          https://pypi.io/packages/source/n/numpy/numpy-1.26.4.tar.gz
# numpy sdist 的 .gitignore 吞掉 clip.h(umathmodule.c 必需)與 lapack_lite
# f2c patch → gitignore-swallow 同上;全樹掃在檔尾統一處理
# cython:numpy 1.26 setup.py 無條件 generate_cython()(>=0.29.30)→ vendor
# 最後一支 0.29.x(self-hosted sdist:含預生成 C,離線 setup.py 可自建)
fetch_tar cython         https://pypi.io/packages/source/c/cython/Cython-0.29.37.tar.gz
# googletest:XLS production 碼用 gtest/gtest_prod.h(FRIEND_TEST;header-only)→
# 只取 include 路徑,不建置不連結
fetch_git googletest     https://github.com/google/googletest v1.15.2
# boringssl:XLS big_int(DSLX 大常數)包 BoringSSL 的 BN_* — 真依賴;只建
# libcrypto(BN 子集)。pin = 上游 MODULE.bazel 的 BCR 0.20251002.0(release tar)
fetch_tar boringssl      https://github.com/google/boringssl/releases/download/0.20251002.0/boringssl-0.20251002.0.tar.gz
# bazel runfiles C++ 庫(XLS 的 get_runfile_path 用;bazel 8 的 tools/cpp/runfiles
# 只是 forwarder)— 抓 rules_cc 0.2.25(= XLS MODULE 的 rules_cc pin)的真實作,
# header 命名空間 alias 由 tools/xls_compat_include/tools/cpp/runfiles/runfiles.h 補
# pprof:XLS pass profiling(passes_profile.cc)吃 profile.proto —
# 單檔 vendor(Apache-2.0;pin = 最後一次改動該檔的 commit)
PPROF_SHA=101d87ff5bc37124090081eb492825d9439a6a53
mkdir -p "$V/pprof/proto"
curl -sSL --retry 3 -o "$V/pprof/proto/profile.proto" \
    "https://raw.githubusercontent.com/google/pprof/$PPROF_SHA/proto/profile.proto"
manifest_add "pprof  raw  https://raw.githubusercontent.com/google/pprof/$PPROF_SHA/proto/profile.proto"
# json11:yosys_util 的 JSON 解析(dropbox/json11;MIT;單 .cpp/.hpp)
J11_SHA=2df9473fb3605980db55ecddf34392a2e832ad35
mkdir -p "$V/json11/libs/json11"
curl -sSL --retry 3 -o "$V/json11/libs/json11/json11.cpp" "https://raw.githubusercontent.com/dropbox/json11/$J11_SHA/json11.cpp"
curl -sSL --retry 3 -o "$V/json11/libs/json11/json11.hpp" "https://raw.githubusercontent.com/dropbox/json11/$J11_SHA/json11.hpp"
manifest_add "json11  raw  https://raw.githubusercontent.com/dropbox/json11/$J11_SHA/{json11.cpp,json11.hpp}"
mkdir -p "$V/bazel-runfiles/tools/cpp/runfiles"
RF_BASE="https://raw.githubusercontent.com/bazelbuild/rules_cc/0.2.25/cc/runfiles"
curl -sSL --retry 3 -o "$V/bazel-runfiles/tools/cpp/runfiles/runfiles.h" "$RF_BASE/runfiles.h"
curl -sSL --retry 3 -o "$V/bazel-runfiles/tools/cpp/runfiles/runfiles_src.cc" "$RF_BASE/runfiles.cc"
# runfiles_src.cc 以 rules_cc 自己的 layout include header → 同一份 header 複製一份
mkdir -p "$V/bazel-runfiles/rules_cc/cc/runfiles"
cp "$V/bazel-runfiles/tools/cpp/runfiles/runfiles.h" \
   "$V/bazel-runfiles/rules_cc/cc/runfiles/runfiles.h"
manifest_add "bazel-runfiles  raw  $RF_BASE/{runfiles.h,runfiles.cc}  (rules_cc 0.2.25)"
# slim boringssl:測試/工具目錄與建置無關
rm -rf "$V/boringssl/crypto/test" "$V/boringssl/ssl/test" "$V/boringssl/fuzz" \
       "$V/boringssl/third_party/wycheproof_testvectors" "$V/boringssl/third_party/googletest" \
       "$V/boringssl/rust" "$V/boringssl/util" "$V/boringssl/ssl/test_data"
# 注意:gen/ 必須保留 — gen/sources.cmake 是 CMake 的檔案清單(根 CMakeLists include);
# pki/ 與 tool/ 也要保留 — install 規則要求 ssl/bssl target 有源,否則 generate 失敗

# ---------------- Phase 6:物理驗證(Magic DRC/PEX、netgen LVS)----------------
# 兩者皆無 release tarball 可依 → pin commit(magic 有 tag、netgen 只有 master)
fetch_git_plain magic  https://github.com/RTimothyEdwards/magic  8.3.715
NETGEN_REV=6135d490f385c41e82aa72f9828e94cc0147141f
fetch_git_plain netgen https://github.com/RTimothyEdwards/netgen "$NETGEN_REV"
# magic:tests/ 與 tcltk/csh/ 不綁建置。⚠️ doc/ 不可刪 — configure 的 AC_OUTPUT
# 列了 doc/Makefile.in(2026-12-13 實證:刪了 configure 直接 error)
rm -rf "$V/magic/tests" "$V/magic/tcltk/csh"
# ---------------- Phase 8:Ibex(RV32IMC,第二個真設計基線)-------------------
# 子模組 = vendor/lowrisc_*(prim/prim_xcelera/ip…):ibex_core.core 經 Bender 引用,
# 離線建置/驗證直接讀 vendor/src/ibex/rtl + vendor/*/rtl 的檔案清單
IBEX_REV=v2.1.0
fetch_git ibex https://github.com/lowRISC/ibex "$IBEX_REV"
# slim ibex:只留 RTL 用的部分 — rtl/ sv/ lint/ syn/ formal/ + lowrisc_ip/ip(prim、
# flash、rv_*)。軟體/驗證子模組(riscv-tests、arch-tests、isa-sim、coremark、
# riscv-dv)屬 cross toolchain 與 DV 範疇,不進 core(RISC-V 軟體走 external repo,
# 見 docs/external-repos.md)
rm -rf "$V/ibex/dv" "$V/ibex/doc" "$V/ibex/ci" "$V/ibex/examples" "$V/ibex/util" \
       "$V/ibex/vendor/riscv-arch-tests" "$V/ibex/vendor/riscv-isa-sim" \
       "$V/ibex/vendor/riscv-tests" "$V/ibex/vendor/riscv-test-env" \
       "$V/ibex/vendor/eembc_coremark" "$V/ibex/vendor/google_riscv-dv" \
       "$V/ibex/vendor/patches" "$V/ibex/vendor/lowrisc_ip/util"
# lowrisc_ip/dv:只留 sva/ — ibex RTL include "dv_fcov_macros.svh"(DV_FCOV 宏,非
# 驗證程式,拿掉會讓綜合/模擬連 RTL 都讀不進來)
# upstream 的 dv/ 子樹整個不取;ibex 唯一需要的是 dv_fcov_macros.svh
# (lowRISC/ip = opentitan 的 hw/ip 子樹,該檔實際在 hw/dv/sv/dv_utils/)
rm -rf "$V/ibex/vendor/lowrisc_ip/dv"
IBEX_IP_REV=$(sed -n 's/.*rev: *//p' "$V/ibex/vendor/lowrisc_ip.lock.hjson" | tr -d ' ')
mkdir -p "$V/ibex/vendor/lowrisc_ip/dv/sva"
curl -sSL --retry 3 -o "$V/ibex/vendor/lowrisc_ip/dv/sva/dv_fcov_macros.svh" \
    "https://raw.githubusercontent.com/lowRISC/opentitan/$IBEX_IP_REV/hw/dv/sv/dv_utils/dv_fcov_macros.svh"

# ---------------- Phase 7:ORFS(OpenROAD-flow-scripts)相容層 ----------------
# pin tag 26Q4(與 vendored OpenROAD 同 release)。上游解壓 ~1.0GB,九成是
# platforms/(793MB,PDK 資料)與大設計 — 只留「flow 本體」與本 suite 有平台的
# 小設計(whitelist 見下;切分規則 = docs/external-repos.md §5):
#   flow/{Makefile,README.md,scripts,util,test} + designs/src/{gcd,riscv32i}
#   + designs/sky130hd/{gcd,riscv32i}
# platforms/sky130hd(20MB)歸 external eda-cad-builder-pdk-sky130 — builder/pdk-sky130.sh
# 解到 share/orfs/flow/platforms/sky130hd(ORFS 以 $(FLOW_HOME)/platforms/<name> 尋址)。
# 其餘 platform(asap7/nangate45/gf180/ihp…)與大設計(ariane/bp/coyote/microwatt…)
# 不進;ibex 設計需 sv2v 轉換(ORFS 路線),本 suite 的 Ibex 綜合走 read_slang,A6 另案。
fetch_tar orfs https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts/archive/refs/tags/26Q4.tar.gz
# slang(SystemVerilog 編譯器前端;external/ 內嵌依賴、無子模組)。pin v11.0 而非最新:
# RTL-BenchLS 的開源評分路線精確要求 pyslang==11.0.0,同源同時產出 slang CLI 與 pyslang
fetch_git slang https://github.com/MikePopoloski/slang v11.0
# slang 的兩個 FetchContent 依賴(external/CMakeLists.txt pin fmt 12.1.0、bindings/ pin
# pybind11 v3.0.4):builder/slang.sh 以 FETCHCONTENT_SOURCE_DIR_<NAME> 指向這兩份本地來源
# (CMake 標準覆寫,不改上游源碼;mimalloc / cpptrace / Catch2 由選項關閉)
fetch_git fmt https://github.com/fmtlib/fmt 12.1.0
fetch_git pybind11 https://github.com/pybind/pybind11 v3.0.4
# flow/platforms/common(上游只有 lcu_kogge_stone.v)= 合成腳本對帶進位鏈加法器的 techmap 來源;
# riscv32i 的 yosys 階段會讀它(2026-12-20 實證:缺檔 → `File ... lcu_kogge_stone.v not found`)
ORFS_KEEP="flow/Makefile flow/README.md flow/scripts flow/util flow/test \
    flow/platforms/common \
    flow/designs/src/gcd flow/designs/src/riscv32i \
    flow/designs/sky130hd/gcd flow/designs/sky130hd/riscv32i"
mkdir -p "$V/orfs.keep"
# whitelist 複製用 tar(macOS BSD cp 無 --parents;tar 兩平台皆有且保目錄結構)
tar -cf - -C "$V/orfs" $ORFS_KEEP | tar -xf - -C "$V/orfs.keep"
rm -rf "$V/orfs" && mv "$V/orfs.keep" "$V/orfs"

# ============ B2/B3 樹 slim(2026-12-12;docs/repo-layout.md)=================
# 原則(pitfalls「slim 刪 vendor 目錄」):每個目標先驗建置綁定才動手。
# 已驗「不可刪」:gmp/mpfr/bison tests(SUBDIRS/ac_config 綁定)、swig Doc/Manual
# (Makefile DOCS)、verilator docs/examples/test_regress(Makefile SUBDIRS)、
# ortools examples(頂層 CMakeLists 無條件 add_subdirectory,見上)、boost
# libs/test(Boost.Test 函式庫,Jamroot 引用)與 tools/build(b2 本體)、
# tools/boost_install(install 生成 BoostConfig.cmake = A→B 介面產物)
# --- B2:boost(b2 以 --with-<lib> 只編宣告過的庫;test/example/benchmark 不在路徑上)---
rm -rf "$V/boost/libs"/*/test "$V/boost/libs"/*/example "$V/boost/libs"/*/benchmark
rm -rf "$V/boost/status" "$V/boost/doc" "$V/boost/more"
rm -rf "$V/boost/tools/boostbook" "$V/boost/tools/docca" "$V/boost/tools/quickbook" \
       "$V/boost/tools/boostlook" "$V/boost/tools/auto_index" "$V/boost/tools/bcp" \
       "$V/boost/tools/boostdep" "$V/boost/tools/inspect"
# (tools/litre 曾在此刪,但它是 committed 樹的一部分 — vendor.sh 重跑會再刪一次,
#  2026-12-13 拔出)
rm -f "$V/boost/tools/index.html" "$V/boost/tools/make-cputime-page.pl"
# --- B2:python 生態 sdist ---
rm -rf "$V/okonomiyaki/okonomiyaki/utils/test_data"   # pypkgs 整包複製,不刪會進套件
rm -rf "$V/meson/test cases"                          # builder 只複製 meson.py + mesonbuild
# numpy 1.26:各子套件的 setup.py 以 add_subpackage('tests') 綁定 tests/ 目錄 —
# 刪了 setup 報 "ValueError: 'numpy/array_api/tests' is not a directory"
# (2026-12-13 Linux fresh-tree 實證;暖樹不會現形)。只刪「沒有被綁定」的 tests/
NUMPY_KEEP_TESTS="tests array_api/tests compat/tests core/tests distutils/tests f2py/tests \
    fft/tests lib/tests linalg/tests ma/tests matrixlib/tests polynomial/tests \
    random/tests testing/tests typing/tests"
( cd "$V/numpy" && find numpy -depth -type d -name tests | while read -r d; do
      case " $NUMPY_KEEP_TESTS " in *" ${d#numpy/} "*) ;; *) rm -rf "$d" ;; esac
  done )
# slim cython:頂層 Tests/(測試腳本)與 Demos/ 不是 package,可刪。
# ⚠️ Cython/Tests/(package 'Cython.Tests')絕不可刪 — setup.py 的 packages 綁定,
# 刪了報 "package directory 'Cython/Tests' does not exist"(2026-12-13 Linux fresh-tree
# 實證;暖樹不會現形)
rm -rf "$V/cython/Tests" "$V/cython/tests" "$V/cython/Demos"
# --- B3:tests(建置開關已 OFF 或未綁)---
rm -rf "$V/boolector/test"      # CMakeLists: if(TESTING) add_subdirectory(test);--no-testing 關閉
rm -rf "$V/bitwuzla/tests"      # meson -Dtesting=disabled
rm -rf "$V/protobuf/tests"      # -Dprotobuf_BUILD_TESTS=OFF
find "$V/tcl" -depth -type d \( -name tests -o -name demos \) -exec rm -rf {} + 2>/dev/null || true
rm -rf "$V/ngspice/examples"    # 僅 Makefile EXTRA_DIST 引用,未綁建置

# 全樹掃掉上游 .gitignore(gitignore-swallow 根治;原 xls/numpy 局部規則已併入此處)
find "$V" -name .gitignore -delete

log "MANIFEST:"
cat "$MANIFEST"
log "du -sh per component:"
du -sh "$V"/* | sort -rh | head -20
log "done."

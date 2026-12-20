#!/usr/bin/env bash
# or-tools v9.14 — OpenROAD gpl/mpl/par 的 LP/CP-SAT 求解引擎
# BUILD_DEPS=OFF:abseil/protobuf/re2/zlib/eigen 全部走我們的靜態建置;
# 外部求解器(COIN-OR/HiGHS/SCIP/GLPK)關閉 — 內建 GLOP(L)+ BOP/CP-SAT 已足
# (OpenROAD 經 generic linear_solver / CP-SAT API 呼叫,不觸及 HiGHS 專屬介面)
set -e
src="$(prepare_src ortools)"
# 安裝版 ortoolsConfig 強制以 stock FindProtobuf(module mode)滿足 protobuf
# 依賴 — module 建出的 target 沒帶 utf8_range 傳遞,openroad 連結會缺
# _utf8_range_* 符號。改為一律 CONFIG mode(我們的 protobuf 是 CMake 安裝)。
# patch 系列:patches/ortools/NNNN-*.patch 依檔名字典序套用(慣例見 patches/README.md;
# 0001 = 上段 protobuf CONFIG mode)
for p in "$PATCHES_DIR"/ortools/*.patch; do patch -d "$src" -p1 < "$p"; done
# system_deps.cmake 硬性 find_package(BZip2 REQUIRED):macOS 靠 SDK 自帶
# libbz2 蒙混,裸離線 Linux 無 libbz2-dev 直接爆 → 顯式指 vendored 靜態庫
# (stock FindBZip2:REQUIRED_VARS = BZIP2_LIBRARIES + BZIP2_INCLUDE_DIR;
#  BZIP2_LIBRARY_RELEASE 經 select_library_configurations 進 BZIP2_LIBRARY)
cmake -B build -S "$src" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/ortools" \
    -DCMAKE_PREFIX_PATH="$LIBS_ROOT/abseil;$LIBS_ROOT/protobuf;$LIBS_ROOT/re2;$LIBS_ROOT/zlib;$LIBS_ROOT/eigen" \
    -DZLIB_ROOT="$LIBS_ROOT/zlib" \
    -DBZip2_ROOT:PATH="$LIBS_ROOT/bzip2" \
    -DBZIP2_INCLUDE_DIR:PATH="$LIBS_ROOT/bzip2/include" \
    -DBZIP2_LIBRARY_RELEASE:FILEPATH="$LIBS_ROOT/bzip2/lib/libbz2.a" \
    -DEIGEN3_INCLUDE_DIR="$LIBS_ROOT/eigen/include/eigen3" \
    -DBUILD_DEPS=OFF \
    -DINSTALL_BUILD_DEPS=OFF \
    -DUSE_COINOR=OFF \
    -DUSE_HIGHS=OFF \
    -DUSE_SCIP=OFF \
    -DUSE_GLPK=OFF \
    -DBUILD_SAMPLES=OFF \
    -DBUILD_EXAMPLES=OFF \
    -DBUILD_DOC=OFF \
    -DBUILD_TESTING=OFF \
    -DBUILD_SHARED_LIBS=OFF
cmake --build build -j"$NPROC"
cmake --install build >/dev/null
ls "$LIBS_ROOT/ortools/lib/cmake" 2>/dev/null

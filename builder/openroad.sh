#!/usr/bin/env bash
# OpenROAD 26Q4 — 布局繞線完整 PnR 工具
# STA 引擎外部共用:USE_SYSTEM_OPENSTA=ON 直接連 _libs/opensta 的 libOpenSTA.a
# (opensta.sh 產出的同一份建置;standalone `sta` 也來自它)
# 依賴全靜態:tcl/boost/zlib/eigen/abseil/spdlog/lemon/cudd/ortools(swig 為建置期工具)
# syn 模組(slang 綜合前端)經 patch 移除 — 綜合由 suite 內 yosys 提供
set -e
src="$(prepare_src openroad)"

# 子模組就地補齊(上游 git submodule 的等價物)
# abc 補進樹內;src/sta(OpenSTA)不需要 — USE_SYSTEM_OPENSTA 且 OPENSTA_HOME
# 直接指 _libs/opensta(install 樹),避免樹內第二份標頭造成 redefinition
mkdir -p "$src/third-party/abc"
cp -Rp "$SRC_DIR/openroad-abc/." "$src/third-party/abc/"

patch -d "$src" -p1 < "$PATCHES_DIR/openroad-skip-syn-slang.patch"
# syn 的 C++ 引用(src/OpenRoad.cc、include/ord/OpenRoad.hh)一併移除
patch -d "$src" -p1 < "$PATCHES_DIR/openroad-skip-syn-sources.patch"
# USE_SYSTEM_OPENSTA 分支:補 Eigen/tcl 的 interface include(上游未覆測的路徑)
patch -d "$src" -p1 < "$PATCHES_DIR/openroad-system-opensta-includes.patch"
# 3dblox 裸名 yaml-cpp 在我們的 vendored 安裝路徑不會命中(上游靠 /usr/local
# 預設搜尋)→ 改用 namespaced imported target 讓 INTERFACE include 正確傳播
patch -d "$src" -p1 < "$PATCHES_DIR/openroad-yaml-cpp-namespaced.patch"
# gui 的 OpenGL 只在 BUILD_GUI=ON 時才找(離線 Linux 不一定有 GL dev)
patch -d "$src" -p1 < "$PATCHES_DIR/openroad-gui-opengl-optional.patch"
# gui 的 icon/desktop 安裝改相對路徑(prefix=/ + DESTDIR 下絕對路徑被判 network path)
patch -d "$src" -p1 < "$PATCHES_DIR/openroad-gui-relative-install.patch"

# swig(建置期生成 binding);OpenMP:macOS 需 brew libomp(無則 configure 明確報錯)
export PATH="$LIBS_ROOT/swig/bin:$LIBS_ROOT/tcl/bin:$TOOLCHAIN_ROOT/bin:$PATH"
OMP_ARGS=()
LNK_ARGS=()
CXXF_ARGS=()
if [ "$ARCH_BASE" = "darwin" ]; then
    libomp_prefix="${LIBOMP_PREFIX:-/opt/homebrew/opt/libomp}"
    [ -d "$libomp_prefix" ] || die "macOS 需要 OpenMP:`brew install libomp`(或 LIBOMP_PREFIX=<路徑>)"
    OMP_ARGS=(-DOpenMP_ROOT="$libomp_prefix")
    # macOS 靜態 libtcl8.6.a 需要 CoreFoundation/CoreServices 符號
    LNK_ARGS=(-DCMAKE_EXE_LINKER_FLAGS="-framework CoreFoundation -framework CoreServices")
    # boost::stacktrace 的 _Unwind_Backtrace 需要 _GNU_SOURCE
    # (上游只對 openroad target 加,odb 等其他 target 也 include stacktrace)
    CXXF_ARGS=(-DCMAKE_CXX_FLAGS="-D_GNU_SOURCE")
fi

cmake -B build -S "$src" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/ \
    "${OMP_ARGS[@]}" \
    "${LNK_ARGS[@]}" \
    "${CXXF_ARGS[@]}" \
    -DUSE_SYSTEM_OPENSTA=ON \
    -DOPENSTA_HOME="$LIBS_ROOT/opensta" \
    -DOPENSTA_LIBRARY="$LIBS_ROOT/opensta/lib/libOpenSTA.a" \
    -DOPENSTA_INCLUDE_DIR="$LIBS_ROOT/opensta/include" \
    -DOPENSTA_EXTRA_INCLUDES:STRING="$LIBS_ROOT/opensta/include;$LIBS_ROOT/opensta/include/sta;$LIBS_ROOT/eigen/include/eigen3;$LIBS_ROOT/tcl/include" \
    -DCUDD_ROOT="$LIBS_ROOT/cudd" \
    -DTCL_LIBRARY="$LIBS_ROOT/tcl/lib/libtcl8.6.a" \
    -DTCL_INCLUDE_PATH="$LIBS_ROOT/tcl/include" \
    -DCMAKE_PREFIX_PATH="$LIBS_ROOT/boost;$LIBS_ROOT/eigen;$LIBS_ROOT/abseil;$LIBS_ROOT/spdlog;$LIBS_ROOT/ortools;$LIBS_ROOT/protobuf;$LIBS_ROOT/re2;$LIBS_ROOT/lemon;$LIBS_ROOT/yaml-cpp;$LIBS_ROOT/zlib" \
    -DZLIB_ROOT="$LIBS_ROOT/zlib" \
    -DBoost_USE_STATIC_LIBS=ON \
    -DENABLE_TESTS=OFF \
    -DBUILD_PYTHON=OFF \
    -DBUILD_GUI=OFF \
    -DBUILD_MAN=OFF \
    -DLINK_TIME_OPTIMIZATION=OFF \
    -DOPENROAD_VERSION=26Q4 \
    -DFETCHCONTENT_FULLY_DISCONNECTED=ON
cmake --build build -j"$NPROC"
DESTDIR="$OUTPUT_DIR" cmake --install build

"$STRIP" "$OUTPUT_DIR/bin/openroad" || true
ls -la "$OUTPUT_DIR/bin/openroad"

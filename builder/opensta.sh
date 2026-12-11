#!/usr/bin/env bash
# OpenSTA — STA 引擎單一建置,兩處共用:
#   1. standalone `sta` binary → stage/bin/sta
#   2. libOpenSTA.a + include/sta → _libs/opensta,供 OpenROAD
#      以 USE_SYSTEM_OPENSTA=ON 直接連結(不再樹內重編 OpenSTA)
# pin = OpenROAD 26Q4 的 src/sta 子模組 sha(ABI 相容保證)
set -e
src="$(prepare_src opensta)"

# tclsh(建置期 FindMessages.tcl)、swig、bison/flex 都要先在 PATH
export PATH="$LIBS_ROOT/tcl/bin:$LIBS_ROOT/swig/bin:$TOOLCHAIN_ROOT/bin:$PATH"

# macOS 靜態 libtcl8.6.a 的 notifier(tclMacOSXNotify.o)要 CFRunLoop 符號
LNK=()
[ "$ARCH_BASE" = "darwin" ] && LNK=(-DCMAKE_EXE_LINKER_FLAGS="-framework CoreFoundation -framework CoreServices")

# 上游 CMakeLists 只 target_link_libraries(ZLIB_LIBRARIES),沒把 include 目錄
# 加進 target(macOS 靠 SDK 內建 zlib.h 蒙混;裸 Linux 無 zlib.h → 編譯失敗)
cmake -B build -S "$src" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/ \
    -DCMAKE_PREFIX_PATH="$LIBS_ROOT/eigen;$LIBS_ROOT/spdlog" \
    -DCUDD_DIR="$LIBS_ROOT/cudd" \
    -DTCL_LIBRARY="$LIBS_ROOT/tcl/lib/libtcl8.6.a" \
    -DTCL_HEADER="$LIBS_ROOT/tcl/include/tcl.h" \
    -DFLEX_INCLUDE_DIR="$TOOLCHAIN_ROOT/include" \
    -DZLIB_ROOT="$LIBS_ROOT/zlib" \
    -DCMAKE_CXX_FLAGS="-I$LIBS_ROOT/zlib/include" \
    -DUSE_TCL_READLINE=OFF \
    -DBUILD_TESTS=OFF \
    "${LNK[@]}" \
    -DCMAKE_INTERPROCEDURAL_OPTIMIZATION_RELEASE=FALSE
cmake --build build -j"$NPROC"
DESTDIR="$OUTPUT_DIR" cmake --install build

# OpenROAD 消費端:同一份靜態庫落 _libs/opensta。
# OPENSTA_HOME 直接指 _libs/opensta,且放入「完整 source 樹」— OpenROAD 的
# consumer(dbSta 等)除了公開標頭還 include OpenSTA 內部標頭(dcalc/…),
# 需要 -I $OPENSTA_HOME;全部只指向這一份樹,避免多份標頭副本造成 redefinition。
rm -rf "$LIBS_ROOT/opensta"
mkdir -p "$LIBS_ROOT/opensta"
cp -Rp "$src/." "$LIBS_ROOT/opensta/"
mkdir -p "$LIBS_ROOT/opensta/lib"
cp -p "$OUTPUT_DIR/lib/libOpenSTA.a" "$LIBS_ROOT/opensta/lib/"
cp -Rp "$OUTPUT_DIR/include/sta/." "$LIBS_ROOT/opensta/include/sta/"

# Format.hh 的 #include <fmt/core.h>(HAVE_CXX_STD_FORMAT=OFF 分支,GCC 11
# 無 std::format):上游把 spdlog bundled fmt 放在 build-tree symlink
# (_spdlog_fmt/fmt),target_include_directories(PUBLIC) 綁的是絕對 build
# 路徑 — install 從不帶走 → 消費端(OpenROAD -I _libs/opensta/include)
# 找不到 fmt/core.h。把 bundled fmt 實佈進兩份 include 樹(stage + _libs),
# <fmt/core.h> 即可解析,免 patch 上游(bundled fmt 為 header-only,免連庫)
FMT_SRC="$LIBS_ROOT/spdlog/include/spdlog/fmt/bundled"
[ -f "$FMT_SRC/core.h" ] || { echo "spdlog bundled fmt 缺 core.h — spdlog 建置異常" >&2; exit 1; }
for dest in "$OUTPUT_DIR/include" "$LIBS_ROOT/opensta/include"; do
    rm -rf "$dest/fmt"
    mkdir -p "$dest/fmt"
    cp -Rp "$FMT_SRC/." "$dest/fmt/"
done

"$STRIP" "$OUTPUT_DIR/bin/sta" || true
ls -la "$OUTPUT_DIR/bin/sta" "$LIBS_ROOT/opensta/lib/libOpenSTA.a"

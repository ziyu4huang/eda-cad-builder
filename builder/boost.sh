#!/usr/bin/env bash
# boost — 靜態庫 → _libs/boost(nextpnr / openFPGALoader / OpenROAD 依賴)
# vendored 樹保留上游完整結構(doc/status/libs/*/test 尚存 — slim 走 vendor.sh
# 規則,見 docs/repo-layout.md B2);此處只編需要的 compiled libs。
# OpenROAD(find_package(Boost CONFIG) + Boost_USE_STATIC_LIBS=ON)額外需要
# json/serialization/random/container/stacktrace/chrono/atomic。
set -e
cd "$(prepare_src boost)"

case "$ARCH_BASE" in
    darwin) toolset=clang ;;
    linux)  toolset=gcc ;;
    *) toolset=clang ;;
esac
# patches/boost/ — 對上游源碼的靜態修改(histogram 剔除),glob 迴圈套用
# (-E:macOS patch 對刪檔 patch 只留 0-byte 檔,GNU patch 會移除;統一清掉空檔)
for p in "$PATCHES_DIR"/boost/*.patch; do
    [ -f "$p" ] || continue
    patch -d . -p1 -E < "$p"
done
./bootstrap.sh --with-toolset="$toolset" \
    --with-libraries=program_options,filesystem,thread,iostreams,regex,json,serialization,random,container,stacktrace,chrono,atomic

./b2 -j"$NPROC" \
    --prefix="$LIBS_ROOT/boost" \
    --layout=system \
    link=static threading=multi variant=release cxxflags=-fPIC \
    --with-program_options --with-system --with-filesystem \
    --with-thread --with-iostreams --with-regex \
    --with-json --with-serialization --with-random --with-container \
    --with-stacktrace --with-chrono --with-atomic \
    -sNO_BZIP2=1 \
    -sZLIB_INCLUDE="$LIBS_ROOT/zlib/include" \
    -sZLIB_LIBPATH="$LIBS_ROOT/zlib/lib" \
    install
# 註:iostreams 必須帶 zlib 支援(OpenROAD odb/utl 的 gzip 功能用 boost::iostreams
# 的 zlib 符號)。macOS 會自動抓 SDK zlib 蒙混,裸 Linux 不餵就整組符號缺席。
# NO_BZIP2=1:iostreams 的 bzip2 支援整組關閉(無 consumer:openroad 的 nm -u
# 零 BZ2_* 符號)— 不關的話 b2 會自動偵測系統 libbz2(macOS SDK 有、容器有
# libbz2-dev 都蒙混過),生成的 config 帶裸名 `bz2` → 消費端 -lbz2:GNU ld 在
# 裸離線機(無 libbz2.so)連結期直接 cannot find -lbz2
# config 裸名釘死(install 後修正,形態 b′ — 改的是 install 生成的 cmake config,
# 內容含建置機路徑,patch 化不可):boost-install 生成的 INTERFACE_LINK_LIBRARIES 對 zlib 寫裸名
# `z`(-lz),解析路徑不受我們控制(裸 Linux 無 libz.so dev symlink 也是爆點)
# → sed 成 vendored 靜態庫絕對路徑;殘餘裸名 bz2(NO_BZIP2 未生效時)一併釘死
for f in "$LIBS_ROOT"/boost/lib/cmake/boost_iostreams-*/libboost_iostreams-variant-*.cmake; do
    [ -f "$f" ] || continue
    sed_i "s|bz2;z|$LIBS_ROOT/bzip2/lib/libbz2.a;z|g" "$f"
    sed_i "s|bz2 z|$LIBS_ROOT/bzip2/lib/libbz2.a z|g" "$f"
    sed_i "s|;z>|;$LIBS_ROOT/zlib/lib/libz.a>|g" "$f"
    sed_i "s|:z>|:$LIBS_ROOT/zlib/lib/libz.a>|g" "$f"
    sed_i "s| z)\$| $LIBS_ROOT/zlib/lib/libz.a)|g" "$f"
done
if grep -rn "bz2" "$LIBS_ROOT/boost/lib/cmake/" 2>/dev/null | grep -v "libbz2.a"; then
    echo "boost cmake config 仍有裸名 bz2 — sed 未生效" >&2
    exit 1
fi
# 驗證 CMake CONFIG 檔(b2 install 會生成 lib/cmake/Boost-<ver>/BoostConfig.cmake)
ls "$LIBS_ROOT/boost"/lib/cmake/Boost-*/BoostConfig.cmake >/dev/null 2>&1 || {
    echo "BoostConfig.cmake 未生成 — OpenROAD 需以 CONFIG mode 找 boost" >&2; exit 1; }

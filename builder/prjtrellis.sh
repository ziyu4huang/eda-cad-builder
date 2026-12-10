#!/usr/bin/env bash
# prjtrellis — ECP5 架構庫(libtrellis)+ pytrellis(建置期,給 nextpnr chipdb 生成)
#            + ecppll/ecppack/ecpunpack(執行期工具 → 套件)
# - 用套件 python(Development 標頭)編 pytrellis;database/misc/util/timing 隨 cmake install
# - ecppack 的 database 路徑 = <exe>/../share/trellis/database(libtrellis 內建相對解析)
#   → 把 share/trellis 佈進套件即天然可搬遷,無需環境變數
set -e
cd "$(prepare_src prjtrellis)/libtrellis"

cmake -B build -S . \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/trellis" \
    -DBUILD_SHARED_LIBS=OFF \
    -DPython3_EXECUTABLE="$STAGE_ROOT/bin/python3" \
    -DCMAKE_PREFIX_PATH="$LIBS_ROOT/boost" \
    -DBoost_USE_STATIC_LIBS=ON \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build build -j"$NPROC"
cmake --install build

# pytrellis 必須落在 <prefix>/lib/trellis/(nextpnr FindTrellis 的查找路徑)
ls "$LIBS_ROOT/trellis/lib/trellis/"pytrellis* >/dev/null 2>&1 || {
    find "$LIBS_ROOT/trellis" -name "pytrellis*"
    die "prjtrellis:pytrellis 未落在 lib/trellis — 檢查安裝佈局"
}

# 執行期工具 + share/trellis 進套件
install -d "$STAGE_ROOT/bin" "$STAGE_ROOT/share"
for t in ecppll ecppack ecpunpack; do
    [ -f "$LIBS_ROOT/trellis/bin/$t" ] && install -m 755 "$LIBS_ROOT/trellis/bin/$t" "$STAGE_ROOT/bin/$t"
done
rm -rf "$STAGE_ROOT/share/trellis"
cp -Rp "$LIBS_ROOT/trellis/share/trellis" "$STAGE_ROOT/share/trellis"
step "share/trellis: $(du -sh "$STAGE_ROOT/share/trellis" | cut -f1)"

# 工具以 @rpath/libtrellis.{dylib,so} 連結(rpath=@loader_path/../lib/trellis)
# → runtime 庫落到套件 lib/trellis/(即 binary 嘗試的路徑)
install -d "$STAGE_ROOT/lib/trellis"
rlib="$LIBS_ROOT/trellis/lib/libtrellis.dylib"
[ -f "$rlib" ] || rlib=$(find "$LIBS_ROOT/trellis/lib" -name "libtrellis*.so*" 2>/dev/null | head -1)
[ -f "$rlib" ] || die "prjtrellis:找不到 libtrellis runtime 庫"
install -m 755 "$rlib" "$STAGE_ROOT/lib/trellis/"

# smoke:ecppll 純 C++ 工具可直接跑
"$STAGE_ROOT/bin/ecppll" --help 2>&1 | head -2 || true

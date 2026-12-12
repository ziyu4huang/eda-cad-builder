#!/usr/bin/env bash
# prjtrellis — ECP5 架構庫(libtrellis)+ pytrellis(建置期,給 nextpnr chipdb 生成)
#            + ecppll/ecppack/ecpunpack(執行期工具 → 套件)
# - 用套件 python(Development 標頭)編 pytrellis;database/misc/util/timing 隨 cmake install
# - ecppack 的 database 路徑 = <exe>/../share/trellis/database(libtrellis 內建相對解析)
#   → 把 share/trellis 佈進套件即天然可搬遷,無需環境變數
set -e
cd "$(prepare_src prjtrellis)/libtrellis"

# 預生成 version.cpp:上游生成條件 =「git 版本變了」或「無 git」;git archive 樹
# (無 .git)+ host 有 git 的組合兩條件皆 false → configure 跳過生成 →
# add_executable 找不到來源檔(Linux 容器無 git 走 NOT GIT_EXECUTABLE 蒙混;
# darwin 酸測樹實證此組合會炸,2026-12-12)。中性字串,版本語意僅裝飾。
mkdir -p build/generated
printf '#include "version.hpp"\nconst std::string git_describe_str = "prjtrellis-vendor";\n' \
    > build/generated/version.cpp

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
[ -f "$rlib" ] || rlib=$(find "$LIBS_ROOT/trellis/lib" \( -name "libtrellis*.dylib" -o -name "libtrellis*.so*" \) 2>/dev/null | head -1)
# 上游 install 規則(:189)落在 ${LIBDIR}/${PROGRAM_PREFIX}trellis = lib/trellis/
# (與 pytrellis 同層)— 不是 lib/ 頂層;舊版假綠 = run_component errexit 漏洞時期
# 本檔最後一行 || true 恆成功吞掉此 die(ce7f77803 修復後首次現形)
[ -f "$rlib" ] || { find "$LIBS_ROOT/trellis" -name "libtrellis*" 2>/dev/null; die "prjtrellis:找不到 libtrellis runtime 庫"; }
install -m 755 "$rlib" "$STAGE_ROOT/lib/trellis/"

# smoke:ecppll 純 C++ 工具可直接跑
"$STAGE_ROOT/bin/ecppll" --help 2>&1 | head -2 || true

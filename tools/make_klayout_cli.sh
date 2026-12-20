#!/usr/bin/env bash
# make_klayout_cli.sh —(網路機)源建 KLayout CLI binary → external mirror
# vendor/external/klayout/cli/<os>-<arch>/ 的組裝產生器(鐵則 3 慣例:網路機
# 產物,離線端 builder 只讀 mirror)。
#
# 背景(docs/external-repos.md §3b-1):wheel 無 CLI;-without-qt 也沒有本體
# (klayout_main 被 Qt 閘、drc/lvs DSL 引擎被 ruby 閘)→ 真 CLI = Qt + ruby +
# libgit2 + python 全建。本腳本 = 實測配方(darwin arm64 已跑通;linux-aarch64
# 需容器內同名全建,見文末)。
#
# 依賴(網路機預裝):
#   darwin: brew qt(僅 qmake 當 Makefile 產生器)+ brew ruby(drc/lvs DSL)+
#           brew libgit2(tlGit;mac 連結走 MAC_LIBGIT2_INC/MAC_LIBGIT2_LIB)
#   python = 本 suite stage 的 CPython(-pyinc/-pylib;embed 用)
#
# 用法:tools/make_klayout_cli.sh [VERSION]   # 預設 0.30.14(與 wheel pin 對齊)
# 產物:vendor/external/klayout/cli/<os>-<arch>/
#   bin/klayout(wrapper:帶 DYLD_LIBRARY_PATH/PYTHONHOME)+ bin/klayout.real(真本體,
#   .app/Contents/MacOS 攤平)+ bin/db_plugins/ + lib/(libklayout_*.dylib + libpython3.12)
#   — 全部經 install_name_tool 改寫為 @rpath 型 + ad-hoc 重簽(darwin);
#   布局 = 自含可直接執行(rpath @loader_path/../lib = lib/;裸 bin/ 布局會 dyld 炸)
set -e
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VER="${1:-0.30.14}"
WORK="$REPO_ROOT/_builds/klayout-cli"
SRC="$WORK/klayout-$VER"
OUT="$WORK/bin-qt"
MIRROR="$REPO_ROOT/vendor/external/klayout/cli/$(uname -s | tr '[:upper:]' '[:lower:]')-$(uname -m)"
STAGE_PY="$REPO_ROOT/output/stage/bin/python3"

mkdir -p "$WORK"
# 1) 來源(github release tarball;skip-existing)
if [ ! -d "$SRC" ]; then
    curl -fsSL -o "$WORK/klayout-$VER.tar.gz" \
        "https://github.com/KLayout/klayout/archive/refs/tags/v$VER.tar.gz"
    tar xzf "$WORK/klayout-$VER.tar.gz" -C "$WORK"
fi

# 2) 全建(qt+ruby+libgit2+python;旗標語意 = 全開,Qt 用 brew 的 qmake)
QMAKE="${QMAKE:-/opt/homebrew/opt/qt/bin/qmake}"
RUBY="${RUBY:-/opt/homebrew/opt/ruby/bin/ruby}"
RBPREFIX="$("$RUBY" -e 'puts RbConfig::CONFIG["prefix"]')"
( cd "$SRC" && MAC_LIBGIT2_INC="$(brew --prefix libgit2)/include" \
    MAC_LIBGIT2_LIB="$(brew --prefix libgit2)/lib" \
    ./build.sh -qmake "$QMAKE" -j"${NPROC:-18}" \
    -python "$STAGE_PY" \
    -pyinc "$REPO_ROOT/output/stage/include/python3.12" \
    -pylib "$REPO_ROOT/output/stage/lib/libpython3.12.dylib" \
    -ruby "$RUBY" \
    -rpath '@loader_path/../lib' -bin "$OUT" -build "$WORK/buildobj-qt" )

# 3) 攤平 + dyld 面修整(install name 改 @rpath 型 + ad-hoc 重簽)
OSARCH="$(uname -s | tr '[:upper:]' '[:lower:]')-$(uname -m)"
rm -rf "$MIRROR"; mkdir -p "$MIRROR/bin" "$MIRROR/lib"
cp -Rp "$OUT/libklayout_"*.dylib* "$MIRROR/lib/"
cp -Rp "$OUT/db_plugins" "$MIRROR/bin/"
cp "$OUT/strm"* "$MIRROR/bin/" 2>/dev/null || true
KAPP="$OUT/klayout.app/Contents/MacOS/klayout"
[ -f "$KAPP" ] || { echo "klayout 本體缺(預期 .app bundle)" >&2; exit 1; }
cp "$KAPP" "$MIRROR/bin/klayout.real"
if [ "$(uname -s)" = Darwin ]; then
    for f in "$MIRROR/bin"/libklayout_*.dylib "$MIRROR/bin"/db_plugins/*.dylib; do
        install_name_tool -id "@rpath/$(basename "$f" | sed 'E s/[.]0[.]30[.]14[.]dylib$/.dylib/; s/[.]0[.]30[.]dylib$/.dylib/')" "$f" 2>/dev/null || true
        for dep in $(otool -L "$f" | awk '/libklayout_/{print $1}'); do
            install_name_tool -change "$dep" "@rpath/$(basename "$dep")" "$f" || true
        done
        codesign -f -s - "$f"
    done
    for dep in $(otool -L "$MIRROR/bin/klayout.real" | awk '/libklayout_/{print $1}'); do
        install_name_tool -change "$dep" "@rpath/$(basename "$dep")" "$MIRROR/bin/klayout.real"
    done
    codesign -f -s - "$MIRROR/bin/klayout.real"
    cat > "$MIRROR/bin/klayout" <<'WRAP'
#!/usr/bin/env bash
# klayout CLI wrapper(自含):rpath = @loader_path/../lib → lib/;PYTHONHOME
# 由環境帶入(stage 慣例)或 mirror 內 python-home/ 自帶
d=$(cd "$(dirname "$0")" && pwd)
export DYLD_LIBRARY_PATH="$d/../lib${DYLD_LIBRARY_PATH:+:$DYLD_LIBRARY_PATH}"
if [ -z "${PYTHONHOME:-}" ] && [ -d "$d/../python-home" ]; then
    export PYTHONHOME="$d/../python-home"
fi
exec "$d/klayout.real" "$@"
WRAP
    chmod +x "$MIRROR/bin/klayout"
fi
cp "$REPO_ROOT/output/stage/lib/libpython3.12.dylib" "$MIRROR/lib/"

# 4) 正典驗證:ORFS 自帶 deck × 本 suite GDS(可給 GDS;無 = 只驗 -v)
"$MIRROR/bin/klayout" -v
if [ -f "$REPO_ROOT/_builds/verify-work/orfs/results/sky130hd/gcd/base/6_final.gds" ]; then
    PYTHONHOME="$REPO_ROOT/output/stage" "$MIRROR/bin/klayout" -b \
        -rd in_gds="$REPO_ROOT/_builds/verify-work/orfs/results/sky130hd/gcd/base/6_final.gds" \
        -rd report_file=/tmp/gcd_drc.lyrdb \
        -r "$REPO_ROOT/output/stage/share/orfs/flow/platforms/sky130hd/drc/sky130hd.lydrc"
    echo "ORFS sky130hd.lydrc × gcd GDS:rc=0,drc report items=$(grep -c '<item>' /tmp/gcd_drc.lyrdb)"
fi

cat <<'NOTE'
組裝完成。mirror 佈署:
  vendor/external/klayout/cli/<os>-<arch>/bin/(已就位)
  — builder/klayout.sh 會偵測 cli/ 並把 dylib 進 stage/lib、本體+plugins 進
    stage/bin;mirror 缺 cli/ 時退回 python shim。
  runtime 前提:brew qt/ruby/libgit2 機器級依賴(darwin;上架 external repo
  前應 bundle 或改靜態,見 external-repos.md §3b-1 的平台矩陣待辦)。
  linux-aarch64:同配方於 oss-eda-ubuntu-prereq 容器內全建(apt qt5/ruby/
  libgit2-dev),另跑一輪。
NOTE

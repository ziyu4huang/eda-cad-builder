#!/usr/bin/env bash
# tools/pack-base.sh — 打包凍結帶(base unit A)建置產物 = 未來 split 的 A→B 介面契約
#
# 用法:
#   tools/pack-base.sh              # 打包 → output/oss-eda-base-<os>-<arch>.tar.xz
#
# 前提:樹已建到凍結帶齊(tools/build.sh STAGE=frozen;35 組件,見 builder/components.tsv)
#
# 內容 = output/stage + _toolchain + _libs/<凍結帶目錄 27 個>
#   (排除活躍帶的 icestorm / opensta / trellis — 與 components.tsv unit 欄同源)
#
# 消費端(解包後):START=icestorm tools/build.sh 續建活躍帶(16 組件)→ verify 61/61
# 真拆觸發條件與遷移步驟見 docs/repo-layout.md §4
set -e
cd "$(dirname "$0")/.."
source builder/common.sh

# 活躍帶組件佔用的 _libs 目錄(其餘 _libs 目錄全屬凍結帶)
ACTIVE_LIBS="icestorm opensta trellis"

MARKER="$STAGE_ROOT/share/eda/components"
[ -f "$MARKER" ] || die "無 $MARKER — 先跑 tools/build.sh STAGE=frozen"
FROZEN_N=$(STAGE=frozen tools/build.sh --list | wc -l | tr -d ' ')
MARKED_N=$(grep -c . "$MARKER" || true)
[ "$MARKED_N" -ge "$FROZEN_N" ] || die "凍結帶未建齊($MARKED_N/$FROZEN_N)— 先跑 tools/build.sh STAGE=frozen"

echo "== 介面產物斷言(A→B 契約)=="
for f in \
    "$STAGE_ROOT/bin/python3" \
    "$TOOLCHAIN_ROOT/bin/cmake" "$TOOLCHAIN_ROOT/bin/bison" "$TOOLCHAIN_ROOT/bin/flex" \
    "$TOOLCHAIN_ROOT/bin/autoconf" "$TOOLCHAIN_ROOT/bin/pkg-config" \
    "$LIBS_ROOT/tcl/bin/tclsh" "$LIBS_ROOT/swig/bin/swig"; do
    [ -e "$f" ] || die "介面產物缺:$f"
done
ls "$LIBS_ROOT"/boost/lib/cmake/Boost-*/BoostConfig.cmake >/dev/null 2>&1 \
    || die "介面產物缺:_libs/boost BoostConfig.cmake"
echo "介面產物齊全(python3 / cmake / bison / flex / autoconf / pkg-config / tclsh / swig / boost-cmake)"

OUT="output/oss-eda-base-$ARCH.tar.xz"
mkdir -p output
echo "== 打包 $OUT =="
LIBARGS=()
for d in "$LIBS_ROOT"/*/; do
    b=$(basename "$d")
    case " $ACTIVE_LIBS " in *" $b "*) continue ;; esac
    LIBARGS+=("_libs/$b")
done
echo "打包 _libs 目錄:${#LIBARGS[@]} 個(凍結帶)"
tar -cJf "$OUT" -C "$REPO_ROOT" output/stage _toolchain "${LIBARGS[@]}"
ls -lh "$OUT"
echo
echo "消費端驗收動線:"
echo "  tar -xf $OUT -C <new-tree>/"
echo "  cd <new-tree> && START=icestorm tools/build.sh && tools/verify.sh && tools/regression.sh"

#!/usr/bin/env bash
# builder/orfs.sh — ORFS(OpenROAD-flow-scripts)相容層:flow 腳本子集 → share/orfs
#
# vendor/src/orfs = tag 26Q4 的 whitelist 子集(tools/vendor.sh 的 Phase 7 段):
# flow/{Makefile,scripts,util,test} + designs/src/{gcd,riscv32i} + designs/sky130hd/*。
# 純腳本、零編譯;platforms/sky130hd 由 builder/pdk-sky130.sh 自 external mirror
# 佈入(ORFS 以 $(FLOW_HOME)/platforms/<name> 尋址,見 docs/external-repos.md §5)。
#
# ibex 設計(A6)建置期 materialize,不進 whitelist(vendor refresh 會以上游 tarball
# 重生 whitelist 樹,authored 檔會被蓋掉):
#   - designs/src/ibex/      = tests/ibex/ibex_core.f 清單的 RTL(vendor/src/ibex
#     v2.1.0;前綴 vendor/src/ibex/ 剝除後原樹複製)+ files.f(剝好前綴的清單)
#   - designs/sky130hd/ibex/ = tests/orfs/ibex/ 三檔(config/sdc/fastroute)
#   → 跑法同其他設計:DESIGN_CONFIG=designs/sky130hd/ibex/config.mk
#     (SYNTH_HDL_FRONTEND=slang = 套件 yosys 的內建 read_slang,見 config.mk 檔頭)
#
# 執行期(ORFS → 本 suite 工具的接線,全部由 environment / verify.sh 提供):
#   YOSYS_EXE / OPENROAD_EXE — variables.mk 對 bundled 路徑的 fallback 失效後靠這兩個
#   KLAYOUT_CMD — command -v klayout 命中 bin/klayout shim(wheel 的 batch 介面子集)
#   PYTHON_EXE — command -v python3 命中套件 python(pyyaml/jinja2 已在 pypkgs)
set -euo pipefail

src="$(prepare_src orfs)"
mkdir -p "$OUTPUT_DIR/share/orfs"
# `src/flow/.` → 既有目錄的「合併式複製」:續建 / ONLY=orfs 增量重建時目的已存在,
# `cp -Rp src/flow dest/flow` 會複製成 dest/flow/flow(巢狀;2026-12-20 實證,與下方 ibex
# 的 cp 行為同一個坑)。不清空目的目錄 — platforms/sky130hd 由 builder/pdk-sky130.sh 佈在
# 同一棵 flow/ 下,在這裡 rm 會把它刪掉。
cp -Rp "$src/flow/." "$OUTPUT_DIR/share/orfs/flow/"
# 腳本位元雙保險(scripts/klayout.sh、test/*.sh;Makefile 以 bash 呼叫本不需 +x,
# 但保留可直接執行的慣例)
find "$OUTPUT_DIR/share/orfs/flow" -name '*.sh' -exec chmod +x {} +

# --- ibex 設計 materialize(A6;詳見檔頭契約)---
IBEX_F="$REPO_ROOT/tests/ibex/ibex_core.f"
[ -f "$IBEX_F" ] || die "缺 $IBEX_F — tests fixture 在 repo 外搬遷?"
[ -f "$REPO_ROOT/tests/orfs/ibex/config.mk" ] || die "缺 tests/orfs/ibex/ 設定三檔(A6 fixture)"
IBEX_SRC_DIR="$OUTPUT_DIR/share/orfs/flow/designs/src/ibex"
# idempotent 重跑:本目錄是本組件專屬產物(非共用),先清再建 — 不清的話暖樹上
# cp -Rp 會把來源目錄複製成「目的地之子目錄」(rtl/rtl/ 巢狀;兩平台 cp 同行為)
rm -rf "$IBEX_SRC_DIR"
# include 目錄整棵複製(清單外的 .svh 如 dv/sva/dv_fcov_macros.svh 只被 -I 引用,
# 不在檔案清單 — 只複製清單檔會在 slang include 解析時炸 "No such file";
# 整目錄是清單的 superset,多出的模組不在 VERILOG_FILES = 不被 slang 讀取)
for d in rtl vendor/lowrisc_ip/ip/prim/rtl \
         vendor/lowrisc_ip/ip/prim_generic/rtl vendor/lowrisc_ip/dv/sva; do
    mkdir -p "$IBEX_SRC_DIR/$(dirname "$d")"
    cp -Rp "$REPO_ROOT/vendor/src/ibex/$d" "$IBEX_SRC_DIR/$d"
done
# 清單剝前綴:vendor/src/ibex/rtl/ibex_alu.sv → rtl/ibex_alu.sv(跳註解與空行)
ibex_files=$(grep -v '^#' "$IBEX_F" | sed '/^$/d')
while IFS= read -r f; do
    rel="${f#vendor/src/ibex/}"
    [ "$rel" != "$f" ] || die "ibex_core.f 路徑不含 vendor/src/ibex/ 前綴:$f"
    mkdir -p "$IBEX_SRC_DIR/$(dirname "$rel")"
    cp -p "$REPO_ROOT/$f" "$IBEX_SRC_DIR/$rel"
done <<< "$ibex_files"
printf '%s\n' "$ibex_files" | sed 's#^vendor/src/ibex/##' > "$IBEX_SRC_DIR/files.f"
mkdir -p "$OUTPUT_DIR/share/orfs/flow/designs/sky130hd/ibex"
cp -p "$REPO_ROOT/tests/orfs/ibex/config.mk" "$REPO_ROOT/tests/orfs/ibex/constraint.sdc" \
      "$REPO_ROOT/tests/orfs/ibex/fastroute.tcl" \
      "$OUTPUT_DIR/share/orfs/flow/designs/sky130hd/ibex/"

# --- i2c 設計 materialize(tests/orfs/i2c-{sv,xls};契約 = tests/i2c/README.md)---
#   designs/src/i2c-sv/  = tests/i2c/rtl/{i2c_master.v,i2c_next.v}(手寫 kernel)
#   designs/src/i2c-xls/ = tests/i2c/xls/shell/i2c_master.v(XLS kernel 是執行期產物:
#     tests/i2c/xls/gen.sh 生到 WORK_HOME,config.mk 經 I2C_XLS_DIR 取用 — 不進 stage)
# 兩個目錄都是本組件專屬產物,先清再建(同 ibex 的巢狀複製教訓)。
for v in sv xls; do
    I2C_SRC="$OUTPUT_DIR/share/orfs/flow/designs/src/i2c-$v"
    rm -rf "$I2C_SRC"; mkdir -p "$I2C_SRC" "$OUTPUT_DIR/share/orfs/flow/designs/sky130hd/i2c-$v"
    cp -p "$REPO_ROOT/tests/orfs/i2c-$v/config.mk" "$REPO_ROOT/tests/orfs/i2c-$v/constraint.sdc" \
          "$OUTPUT_DIR/share/orfs/flow/designs/sky130hd/i2c-$v/"
done
cp -p "$REPO_ROOT/tests/i2c/rtl/i2c_master.v" "$REPO_ROOT/tests/i2c/rtl/i2c_next.v" \
      "$OUTPUT_DIR/share/orfs/flow/designs/src/i2c-sv/"
cp -p "$REPO_ROOT/tests/i2c/xls/shell/i2c_master.v" "$OUTPUT_DIR/share/orfs/flow/designs/src/i2c-xls/"

# --- smoke:樹完整性(結構層;跨組件的 make -n 乾跑在 pdk-sky130.sh —
#  variables.mk 在解析期就 include platforms/<name>/config.mk,platform 由
#  pdk-sky130 組件在本組件之後佈入)---
FLOW="$OUTPUT_DIR/share/orfs/flow"
for p in Makefile scripts/klayout.sh scripts/variables.mk util/def2stream.py \
         designs/src/gcd/gcd.v designs/sky130hd/gcd/config.mk \
         designs/src/riscv32i designs/sky130hd/riscv32i/config.mk \
         designs/src/i2c-sv/i2c_next.v designs/sky130hd/i2c-sv/config.mk \
         designs/src/i2c-xls/i2c_master.v designs/sky130hd/i2c-xls/config.mk \
         designs/src/ibex/files.f designs/src/ibex/rtl/ibex_core.sv \
         designs/sky130hd/ibex/config.mk; do
    [ -e "$FLOW/$p" ] || die "ORFS 子集缺 $p(vendor slim 的 whitelist 變了?)"
done
ibex_n=$(grep -cv '^#' "$FLOW/designs/src/ibex/files.f")
step "orfs 完成(share/orfs;whitelist 樹完整性通過 + ibex 設計 ${ibex_n} 檔 materialized)"

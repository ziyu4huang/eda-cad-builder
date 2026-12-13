#!/usr/bin/env bash
# builder/orfs.sh — ORFS(OpenROAD-flow-scripts)相容層:flow 腳本子集 → share/orfs
#
# vendor/src/orfs = tag 26Q4 的 whitelist 子集(tools/vendor.sh 的 Phase 7 段):
# flow/{Makefile,scripts,util,test} + designs/src/{gcd,riscv32i} + designs/sky130hd/*。
# 純腳本、零編譯;platforms/sky130hd 由 builder/pdk-sky130.sh 自 external mirror
# 佈入(ORFS 以 $(FLOW_HOME)/platforms/<name> 尋址,見 docs/external-repos.md §5)。
#
# 執行期(ORFS → 本 suite 工具的接線,全部由 environment / verify.sh 提供):
#   YOSYS_EXE / OPENROAD_EXE — variables.mk 對 bundled 路徑的 fallback 失效後靠這兩個
#   KLAYOUT_CMD — command -v klayout 命中 bin/klayout shim(wheel 的 batch 介面子集)
#   PYTHON_EXE — command -v python3 命中套件 python(pyyaml/jinja2 已在 pypkgs)
set -euo pipefail

src="$(prepare_src orfs)"
mkdir -p "$OUTPUT_DIR/share/orfs"
cp -Rp "$src/flow" "$OUTPUT_DIR/share/orfs/flow"
# 腳本位元雙保險(scripts/klayout.sh、test/*.sh;Makefile 以 bash 呼叫本不需 +x,
# 但保留可直接執行的慣例)
find "$OUTPUT_DIR/share/orfs/flow" -name '*.sh' -exec chmod +x {} +

# --- smoke:樹完整性(結構層;跨組件的 make -n 乾跑在 pdk-sky130.sh —
#  variables.mk 在解析期就 include platforms/<name>/config.mk,platform 由
#  pdk-sky130 組件在本組件之後佈入)---
FLOW="$OUTPUT_DIR/share/orfs/flow"
for p in Makefile scripts/klayout.sh scripts/variables.mk util/def2stream.py \
         designs/src/gcd/gcd.v designs/sky130hd/gcd/config.mk \
         designs/src/riscv32i designs/sky130hd/riscv32i/config.mk; do
    [ -e "$FLOW/$p" ] || die "ORFS 子集缺 $p(vendor slim 的 whitelist 變了?)"
done
step "orfs 完成(share/orfs;${#}-whitelist 樹完整性通過)"

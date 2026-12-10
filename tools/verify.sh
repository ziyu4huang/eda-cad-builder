#!/usr/bin/env bash
# tools/verify.sh — 對 output/stage 做煙囪驗證:
#   1. 每工具版本檢查
#   2. ICE40 端到端:yosys synth → nextpnr → icepack → 位元流
#   3. 模擬:iverilog/vvp、verilator(lint + binary sim)
set -e
cd "$(dirname "$0")/.."
source builder/common.sh

export PATH="$STAGE_ROOT/bin:$PATH"
# verilator 5 的 wrapper 以自身路徑定位,不需要 VERILATOR_ROOT
unset VERILATOR_ROOT
# Linux:vvp 對裸名 libvvp.so 需要(等同 environment 的搬遷行為)
if [ "$(uname)" != "Darwin" ]; then
    export LD_LIBRARY_PATH="$STAGE_ROOT/lib:${LD_LIBRARY_PATH:-}"
fi
WORK="$BUILDS_ROOT/verify-work"
rm -rf "$WORK"; mkdir -p "$WORK"

pass=0; fail=0
ok()   { printf '\033[32mPASS\033[0m %s\n' "$*"; pass=$((pass+1)); }
bad()  { printf '\033[31mFAIL\033[0m %s\n' "$*"; fail=$((fail+1)); }
run()  { # run <desc> <cmd...>
    local desc="$1"; shift
    if "$@" >/dev/null 2>&1; then ok "$desc"; else bad "$desc"; fi
}

echo "== tool versions =="
run "yosys"          yosys -V
run "nextpnr-ice40"  nextpnr-ice40 --version
run "iverilog"       iverilog -V 2>/dev/null
run "vvp"            vvp -V 2>/dev/null
run "verilator"      verilator --version
if command -v icepack >/dev/null 2>&1; then
    ok "icepack"
else
    bad "icepack"
fi
run "openFPGALoader" openFPGALoader --help

echo "== ICE40 end-to-end =="
if yosys -p "read_verilog tests/blinky.v; synth_ice40 -top blinky -json $WORK/blinky.json" >/dev/null 2>&1 \
   && nextpnr-ice40 --up5k --package sg48 --json "$WORK/blinky.json" --pcf tests/blinky.pcf \
        --asc "$WORK/blinky.asc" --freq 12 >/dev/null 2>&1 \
   && icepack "$WORK/blinky.asc" "$WORK/blinky.bin" >/dev/null 2>&1 \
   && [ -s "$WORK/blinky.bin" ]; then
    ok "yosys → nextpnr-ice40 → icepack ($WORK/blinky.bin)"
else
    bad "ICE40 end-to-end flow"
fi

echo "== simulation =="
if iverilog -o "$WORK/sim_vvp" tests/counter.v tests/counter_tb.v >/dev/null 2>&1 \
   && vvp "$WORK/sim_vvp" 2>/dev/null | grep -q PASS; then
    ok "iverilog/vvp counter sim"
else
    bad "iverilog/vvp counter sim"
fi
run "verilator lint"  verilator --lint-only tests/counter.v --top-module counter
if verilator --binary --timing -Mdir "$WORK/vbuild" -o simv \
      tests/counter.v tests/counter_tb.v --top-module tb_counter >/dev/null 2>&1 \
   && "$WORK/vbuild/simv" 2>/dev/null | grep -q PASS; then
    ok "verilator --binary counter sim"
else
    bad "verilator --binary counter sim"
fi

echo "== summary: $pass pass, $fail fail =="
[ "$fail" -eq 0 ]

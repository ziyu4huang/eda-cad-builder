#!/usr/bin/env bash
# tools/verify.sh — 對 output/stage 做煙囪驗證:
#   1. 每工具版本檢查
#   2. ICE40 端到端:yosys synth → nextpnr → icepack → 位元流
#   3. 模擬:iverilog/vvp、verilator(lint + binary sim)
#   4. STA/PnR:sta(OpenSTA)端到端時序分析、openroad 版本與 Tcl 啟動
set -e
cd "$(dirname "$0")/.."
source builder/common.sh

export PATH="$STAGE_ROOT/bin:$PATH"
# verilator 5 的 wrapper 以自身路徑定位,不需要 VERILATOR_ROOT
unset VERILATOR_ROOT
# sta/openroad 內嵌 Tcl 直譯器的 script library(init.tcl 等)
if [ -d "$STAGE_ROOT/share/tcl8.6" ]; then
    export TCL_LIBRARY="$STAGE_ROOT/share/tcl8.6"
fi
# Linux:vvp 對裸名 libvvp.so 需要(等同 environment 的搬遷行為);
# macOS:shared libpython 的 consumer(pytrellis 等)以 DYLD 路徑收斂
if [ "$(uname)" != "Darwin" ]; then
    export LD_LIBRARY_PATH="$STAGE_ROOT/lib:${LD_LIBRARY_PATH:-}"
else
    export DYLD_LIBRARY_PATH="$STAGE_ROOT/lib:${DYLD_LIBRARY_PATH:-}"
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

echo "== STA / PnR =="
run "sta"       sta -version
run "openroad"  openroad -version

echo "== Phase 2:SMT solvers =="
run "z3"        z3 -version
run "yices-smt2" yices-smt2 --version
run "boolector" boolector --version
run "bitwuzla"  bitwuzla --version
for t in btormc yices yices-sat; do
    if command -v "$t" >/dev/null 2>&1; then ok "$t"; else bad "$t"; fi
done

echo "== Phase 2:formal 前端 =="
run "sby" sby --version
run "eqy" eqy --version
run "mcy" mcy --help
run "yosys-smtbmc" yosys-smtbmc --help

echo "== Phase 2:ECP5 =="
run "nextpnr-ecp5" nextpnr-ecp5 --version
if command -v ecppack >/dev/null 2>&1 && command -v ecppll >/dev/null 2>&1 \
   && command -v ecpunpack >/dev/null 2>&1; then
    ok "ecppack/ecppll/ecpunpack"
else
    bad "ecppack/ecppll/ecpunpack"
fi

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

echo "== STA end-to-end(OpenSTA 煙囪:asap7 liberty + reg1 設計)=="
# sta binary 與 openroad 共用同一份 libOpenSTA.a — 此測試直接驗證該引擎可用
cat > "$WORK/sta_smoke.tcl" <<EOF
read_liberty $REPO_ROOT/tests/sta/asap7_small_ss.lib.gz
read_verilog $REPO_ROOT/tests/sta/reg1_asap7.v
link_design top
create_clock -name clk -period 500 {clk1 clk2 clk3}
set_input_delay -clock clk 1 {in1 in2}
set_input_transition 10 {in1 in2 clk1 clk2 clk3}
set_propagated_clock {clk1 clk2 clk3}
report_checks -path_delay max
EOF
if sta -no_splash -no_init -exit "$WORK/sta_smoke.tcl" > "$WORK/sta_report.txt" 2>&1 \
   && grep -q "slack" "$WORK/sta_report.txt"; then
    ok "sta: read_liberty → link → report_checks ($WORK/sta_report.txt)"
else
    bad "sta end-to-end flow(見 $WORK/sta_report.txt)"
fi
# openroad 內嵌同一 OpenSTA + tcl 啟動通路
echo 'puts "OPENROAD_SMOKE_OK"' > "$WORK/or_smoke.tcl"
if openroad -no_splash -no_init -exit "$WORK/or_smoke.tcl" 2>&1 | grep -q OPENROAD_SMOKE_OK; then
    ok "openroad: Tcl 直譯器啟動 + script 執行"
else
    bad "openroad Tcl smoke"
fi

echo "== ASIC P&R end-to-end(OpenROAD:asap7 floorplan→place→CTS→route)=="
# yosys 綜合(dfflibmap+abc 對 asap7 trimmed lib)→ OpenROAD 全流程;
# 產物:pnr_netlist.v / pnr_flow.log / pnr_drc.rpt / pnr_out.def
if yosys -p "read_verilog tests/pnr/pnr_counter.v; synth -top top -flatten; \
        dfflibmap -liberty tests/pnr/asap7_pnr_seq_ss.lib; \
        abc -liberty tests/pnr/asap7_pnr_cells_ss.lib; clean; \
        write_verilog -noattr $WORK/pnr_netlist.v" >/dev/null 2>&1 \
   && env REPO_ROOT="$REPO_ROOT" WORK_DIR="$WORK" \
        openroad -no_splash -no_init -exit tests/pnr/pnr_flow.tcl \
        > "$WORK/pnr_flow.log" 2>&1; then
    ok "yosys → OpenROAD P&R floorplan→place→CTS→GRT→DRT ($WORK/pnr_flow.log)"
else
    bad "OpenROAD P&R end-to-end flow(見 $WORK/pnr_flow.log)"
fi
# detailed_route 的 DRC 報告:零 violation = 空檔
if [ -f "$WORK/pnr_drc.rpt" ] && [ ! -s "$WORK/pnr_drc.rpt" ]; then
    ok "OpenROAD DRT 零 violation"
else
    bad "OpenROAD DRT violation(見 $WORK/pnr_drc.rpt)"
fi
if grep -q "slack (MET)" "$WORK/pnr_flow.log" 2>/dev/null \
   && grep -qE "^COMPONENTS [1-9][0-9]* " "$WORK/pnr_out.def" 2>/dev/null; then
    ok "P&R 產物:DEF instance > 0 + STA slack MET"
else
    bad "P&R 產物檢查(DEF/slack,見 $WORK/)"
fi

echo "== ECP5 end-to-end =="
if yosys -p "read_verilog tests/ecp5/counter.v; synth_ecp5 -top counter -json $WORK/ecp5.json" >/dev/null 2>&1 \
   && nextpnr-ecp5 --25k --package CABGA381 --json "$WORK/ecp5.json" \
        --textcfg "$WORK/ecp5.config" --lpf-allow-unconstrained >/dev/null 2>&1 \
   && ecppack --input "$WORK/ecp5.config" --bit "$WORK/ecp5.bit" >/dev/null 2>&1 \
   && [ -s "$WORK/ecp5.bit" ]; then
    ok "yosys synth_ecp5 → nextpnr-ecp5 → ecppack ($WORK/ecp5.bit)"
else
    bad "ECP5 end-to-end flow(見 $WORK/ 下產物)"
fi

echo "== formal(sby/smtbmc)smoke =="
# yosys write_smt2 → yosys-smtbmc(直接驅動,不經 sby)
if yosys -p "read_verilog -formal tests/formal/counter_fv.v; prep -top counter_fv; write_smt2 -wires $WORK/counter_fv.smt2" >/dev/null 2>&1 \
   && yosys-smtbmc -s yices -t 6 "$WORK/counter_fv.smt2" > "$WORK/smtbmc.log" 2>&1 \
   && grep -qi "pass" "$WORK/smtbmc.log"; then
    ok "yosys write_smt2 → yosys-smtbmc(yices)-t 6 ($WORK/smtbmc.log)"
else
    bad "smtbmc smoke(見 $WORK/smtbmc.log)"
fi
# sby 前端(BMC,yices)
if cp tests/formal/counter_fv.v tests/formal/counter_bmc_yices.sby "$WORK/" \
   && (cd "$WORK" && sby -f counter_bmc_yices.sby) >/dev/null 2>&1; then
    ok "sby BMC(yices)counter_fv PASS"
else
    bad "sby BMC smoke(見 $WORK/counter_bmc_yices/)"
fi
# yosys ENABLE_TCL:yosys -c 跑 Tcl 腳本
echo 'puts "YOSYS_TCL_OK"' > "$WORK/tcl_smoke.tcl"
if yosys -c "$WORK/tcl_smoke.tcl" 2>/dev/null | grep -q YOSYS_TCL_OK; then
    ok "yosys Tcl 介面(ENABLE_TCL)"
else
    bad "yosys Tcl smoke"
fi
# yosys ENABLE_PLUGINS:載入 eqy plugin
if yosys -p "plugin -i eqy_partition" >/dev/null 2>&1; then
    ok "yosys plugin 機制(ENABLE_PLUGINS,eqy_partition)"
else
    bad "yosys plugin 載入 smoke"
fi

echo "== icebox python 工具群 =="
# 註:icestorm main 的 icebox_asc2hlc/hlc2asc 對 PnR 產生的 asc 有上游缺陷
#     (IO tile ieren 缺口)→ smoke 改用 stat/html/vlog + icepack↔iceunpack roundtrip
if yosys -p "read_verilog tests/counter.v; synth_ice40 -top counter -json $WORK/counter_1k.json" >/dev/null 2>&1 \
   && nextpnr-ice40 --hx1k --package tq144 --json "$WORK/counter_1k.json" --asc "$WORK/counter_1k.asc" >/dev/null 2>&1; then
    if icebox_stat "$WORK/counter_1k.asc" >/dev/null 2>&1 \
       && icebox_explain "$WORK/counter_1k.asc" >/dev/null 2>&1; then
        ok "icebox_stat + icebox_explain(hx1k)"
    else
        bad "icebox stat/explain"
    fi
    if icebox_vlog "$WORK/counter_1k.asc" > "$WORK/counter_1k_vlog.v" 2>/dev/null \
       && grep -q "module" "$WORK/counter_1k_vlog.v"; then
        ok "icebox_vlog(asc → verilog)"
    else
        bad "icebox_vlog smoke"
    fi
else
    bad "icebox 前置:hx1k PnR asc 生成"
fi
if iceunpack "$WORK/blinky.bin" > "$WORK/blinky_rt.asc" 2>/dev/null \
   && [ -s "$WORK/blinky_rt.asc" ]; then
    ok "icepack → iceunpack roundtrip(up5k)"
else
    bad "icepack/unpack roundtrip"
fi

echo "== python HDL(amaranth/migen)=="
if output/stage/bin/python3 tests/pyhdl/amaranth_counter.py "$WORK/amaranth.il" >/dev/null 2>&1 \
   && yosys -p "read_rtlil $WORK/amaranth.il; check -assert; stat" >/dev/null 2>&1; then
    ok "amaranth elaborate → yosys read_rtlil"
else
    bad "amaranth smoke"
fi
if output/stage/bin/python3 tests/pyhdl/migen_counter.py "$WORK/migen.v" >/dev/null 2>&1 \
   && yosys -p "read_verilog $WORK/migen.v; check -assert; stat" >/dev/null 2>&1; then
    ok "migen elaborate → yosys read_verilog"
else
    bad "migen smoke"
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

echo "== ngspice(SPICE 電路模擬)=="
run "ngspice" ngspice -v
# RC step 響應 .measure:tau = R*C = 1ns,t=5ns 後 v(out) = 1-exp(-5) ≈ 0.99326
# 註:寫檔再 grep — common.sh 的 pipefail 下,grep -q 早退會讓 ngspice 吃
#     SIGPIPE(141)蓋掉 grep 的 0;stdin /dev/null 防 batch 後落進互動迴圈
if ngspice -b tests/ngspice/rc_net.sp < /dev/null \
        > "$WORK/ngspice_rc.log" 2>&1 \
   && grep -qE "v_out_5tau[[:space:]]*=[[:space:]]*9\.93[0-9]*e-01" \
        "$WORK/ngspice_rc.log"; then
    ok "ngspice RC transient .measure(9.9326e-01 = 1-exp(-5))"
else
    bad "ngspice e2e(RC transient .measure,見 $WORK/ngspice_rc.log)"
fi

echo "== cocotb(python testbench → iverilog VPI)=="
SITE_REL="$("$STAGE_ROOT/bin/python3" -c 'import sysconfig; print(sysconfig.get_path("purelib"))')"
case "$SITE_REL" in
    "$STAGE_ROOT"*) SITE="$SITE_REL" ;;
    /*)             SITE="$STAGE_ROOT$SITE_REL" ;;
    *)              SITE="$STAGE_ROOT/$SITE_REL" ;;
esac
# LIBPYTHON_LOC:embed.cpp 定位 libpython(build 期未烤出正確值 → runtime 顯式給)
LIBPYTHON="$STAGE_ROOT/lib/libpython3.12.dylib"
[ "$(uname)" != "Darwin" ] && LIBPYTHON="$STAGE_ROOT/lib/libpython3.12.so.1.0"
if iverilog -g2012 -o "$WORK/cocotb_sim.vvp" tests/cocotb/cocotb_counter.v >/dev/null 2>&1 \
   && MODULE=cocotb_counter_test TOPLEVEL=cocotb_counter TOPLEVEL_LANG=verilog \
        PYTHONPATH="$SITE:$REPO_ROOT/tests/cocotb" PYTHONHOME="$STAGE_ROOT" \
        LIBPYTHON_LOC="$LIBPYTHON" \
        vvp -M "$SITE/cocotb/libs" -m libcocotbvpi_icarus \
        "$WORK/cocotb_sim.vvp" > "$WORK/cocotb_out.log" 2>&1 \
   && grep -qE "PASS=1 FAIL=0" "$WORK/cocotb_out.log"; then
    ok "cocotb python testbench → vvp VPI(count 1..5,PASS=1 FAIL=0)"
else
    bad "cocotb e2e(見 $WORK/cocotb_out.log)"
fi

echo "== fusesoc(專案管理 → edalize → iverilog)=="
# --cores-root 是主選項(須在 run 前);icarus = edalize 0.4 的 iverilog backend 名
if (cd "$WORK" && fusesoc --cores-root "$REPO_ROOT/tests" \
        run --target sim counter) > "$WORK/fusesoc.log" 2>&1 \
   && grep -q "^PASS" "$WORK/fusesoc.log"; then
    ok "fusesoc core 解析 → edalize → icarus 模擬(counter sim PASS)"
else
    bad "fusesoc e2e(見 $WORK/fusesoc.log)"
fi

echo "== openroad 自含性(vendored bzip2)=="
# or-tools 對 BZip2::BZip2 是 PUBLIC link:若解析到系統 shared libbz2,openroad
# 會帶 libbz2 runtime DT_NEEDED(裸離線機沒裝 libbz2-1.0 就直接啟不來)。
# vendored 靜態連結後不得殘留任何 bz2 動態依賴(兩平台都查)
if [ "$(uname)" = "Darwin" ]; then
    BZ2DEP=$(otool -L "$STAGE_ROOT/bin/openroad" 2>/dev/null | grep -i "bz2" || true)
else
    BZ2DEP=$(readelf -d "$STAGE_ROOT/bin/openroad" 2>/dev/null | grep -i "bz2" || true)
fi
if [ -z "$BZ2DEP" ]; then
    ok "openroad 無 libbz2 動態依賴(靜態連結 vendored libbz2.a)"
else
    bad "openroad 仍動態依賴系統 libbz2:$BZ2DEP"
fi

echo "== summary: $pass pass, $fail fail =="
[ "$fail" -eq 0 ]

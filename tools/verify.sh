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

pass=0; fail=0; skip=0
# --- 組件可用性守衛(P2 選擇性建置)------------------------------------------
# stage marker(build.sh 寫)記錄已建組件;區塊前 guard <comps csv>:
#   缺任一組件 → 該區塊 ok/bad 轉記 SKIP(帶理由),不計 FAIL
# 無 marker = 全量建置(或 P3a 前的舊 stage)→ 守衛全開,末段斷言 skip==0
MARKER="$STAGE_ROOT/share/eda/components"
SKIP_ZONE=""
# 單一判決行(iteration2-plan A1;L0098):exit ≠ 0 時,輸出最後一行必為
#   VERIFY: RED (rc=N) — <第一個原因>
# 2026-12-24 / 12-27 的教訓:Linux verify 印「== summary: 139 pass, 0 fail」後因登錄表斷言 exit 1,
# 看起來全綠、實際紅燈 — summary 的 pass 數不是判決,exit 碼才是;現在兩者不可能默默不一致。
FIRST_FAIL=""
note_fail() { [ -n "$FIRST_FAIL" ] || FIRST_FAIL="$*"; }
verify_exit() { # EXIT trap:rc ≠ 0 一律補判決行(set -e 中止也涵蓋:沒有記錄到原因就明說)
    local rc=$?
    if [ "$rc" -ne 0 ]; then
        printf 'VERIFY: RED (rc=%s) — %s\n' "$rc" "${FIRST_FAIL:-未記錄到閘失敗(set -e / 外部指令中止;見上方最後一個 FAIL 或 error 行)}"
    fi
}
trap verify_exit EXIT
ok()   { if [ -n "$SKIP_ZONE" ]; then printf 'SKIP %s(%s)\n' "$*" "$SKIP_ZONE"; skip=$((skip+1)); return 0; fi
         # 閘登錄表捕獲(tools/verify-gates.sh capture):行號 + 當前 guard + 時間戳 + 描述;未設 env = 零影響
         if [ -n "${VERIFY_GATE_LOG:-}" ]; then printf '%s\t%s\t%s\t%s\t%s\n' "${RUN_SITE:-${BASH_LINENO[0]}}" "${LAST_GUARD:-}" "$(date +%s)" "$pass" "$*" >> "$VERIFY_GATE_LOG"; fi
         printf '\033[32mPASS\033[0m %s\n' "$*"; pass=$((pass+1)); }
bad()  { if [ -n "$SKIP_ZONE" ]; then printf 'SKIP %s(%s)\n' "$*" "$SKIP_ZONE"; skip=$((skip+1)); return 0; fi
         note_fail "$*"; printf '\033[31mFAIL\033[0m %s\n' "$*"; fail=$((fail+1)); }
have_all() { # have_all comp,csv → 0 = 全部已建
    [ -f "$MARKER" ] || return 0
    local IFS=, c
    for c in $1; do grep -qxF "$c" "$MARKER" 2>/dev/null || return 1; done
    return 0
}
guard() { # guard <comps csv> — 缺組件時啟用 SKIP 區(直到下一次 guard)
    LAST_GUARD="$1"   # 只記錄給閘登錄表捕獲用(不改行為)
    if have_all "$1"; then SKIP_ZONE=""; else
        SKIP_ZONE="未建置:$1(GROUP/STAGE 選擇性建置模式)"
        echo "   [skip-zone] $SKIP_ZONE"
    fi
}
run()  { # run <desc> <cmd...>
    local desc="$1"; shift
    RUN_SITE="${BASH_LINENO[0]}"   # 只給閘登錄表捕獲:記 run 的呼叫點(ok() 自己看到的是 run() 內的行號)
    if "$@" >/dev/null 2>&1; then ok "$desc"; else bad "$desc"; fi
    RUN_SITE=""
}
[ -x "$STAGE_ROOT/bin/python3" ] \
    || die "stage 缺 bin/python3 — 先跑 tools/build.sh(選擇性建置也必含 python:boot 閉包)"

echo "== tool versions =="
guard yosys;        run "yosys"          yosys -V
guard nextpnr-ice40; run "nextpnr-ice40"  nextpnr-ice40 --version
guard iverilog;     run "iverilog"       iverilog -V 2>/dev/null
guard iverilog;     run "vvp"            vvp -V 2>/dev/null
guard verilator;    run "verilator"      verilator --version
guard icestorm
if command -v icepack >/dev/null 2>&1; then
    ok "icepack"
else
    bad "icepack"
fi
guard openfpgaloader; run "openFPGALoader" openFPGALoader --help

echo "== STA / PnR =="
guard opensta; run "sta"       sta -version
guard openroad; run "openroad"  openroad -version

echo "== Phase 2:SMT solvers =="
guard z3;         run "z3"        z3 -version
guard yices;      run "yices-smt2" yices-smt2 --version
guard boolector;  run "boolector" boolector --version
guard bitwuzla;   run "bitwuzla"  bitwuzla --version
for t in btormc yices yices-sat; do
    guard $([ "$t" = btormc ] && echo boolector || echo yices)
    if command -v "$t" >/dev/null 2>&1; then ok "$t"; else bad "$t"; fi
done

echo "== Phase 2:formal 前端 =="
guard sby;   run "sby" sby --version
guard eqy;   run "eqy" eqy --version
guard mcy;   run "mcy" mcy --help
guard yosys; run "yosys-smtbmc" yosys-smtbmc --help

echo "== SV 前端:slang(獨立 driver + pyslang;綜合前端另見 yosys 內建 read_slang)=="
guard slang; run "slang" slang --version
guard slang,python
if slang tests/slang/sv_counter.sv --ast-json "$WORK/slang-counter.ast.json" > "$WORK/slang-counter.log" 2>&1 \
   && grep -q '"kind": "Instance' "$WORK/slang-counter.ast.json" \
   && grep -q "Build succeeded: 0 errors, 0 warnings" "$WORK/slang-counter.log"; then
    ok "slang elaboration(SV → --ast-json,零診斷)"
else
    bad "slang elaboration(見 $WORK/slang-counter.log)"
fi
if "$STAGE_ROOT/bin/python3" -c 'import pyslang, pyslang.syntax; assert pyslang.__version__.startswith("11.0")' \
        > "$WORK/pyslang.log" 2>&1; then
    ok "pyslang 11.0 import(stage python;RTL-BenchLS 開源評分路線的 pin)"
else
    bad "pyslang import(見 $WORK/pyslang.log)"
fi

echo "== Phase 2:ECP5 =="
guard nextpnr-ecp5; run "nextpnr-ecp5" nextpnr-ecp5 --version
guard prjtrellis
if command -v ecppack >/dev/null 2>&1 && command -v ecppll >/dev/null 2>&1 \
   && command -v ecpunpack >/dev/null 2>&1; then
    ok "ecppack/ecppll/ecpunpack"
else
    bad "ecppack/ecppll/ecpunpack"
fi

echo "== ICE40 end-to-end =="
guard yosys,nextpnr-ice40,icestorm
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
guard opensta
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
guard openroad
if openroad -no_splash -no_init -exit "$WORK/or_smoke.tcl" 2>&1 | grep -q OPENROAD_SMOKE_OK; then
    ok "openroad: Tcl 直譯器啟動 + script 執行"
else
    bad "openroad Tcl smoke"
fi

echo "== ASIC P&R end-to-end(OpenROAD:asap7 floorplan→place→CTS→route)=="
guard yosys,openroad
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
guard yosys,nextpnr-ecp5,prjtrellis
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
# ⚠️ v0.71 起前置流程需要 async2sync:write_smt2 拒收 $check(assert/assume)cell
#    — 0.44 時代 prep 完直接寫即可,升級後不加會 "Unsupported cell type $check"
#    (sby 前端不受影響:sby 自己按 mode 插 formal 前置)
guard yosys,yices
if yosys -p "read_verilog -formal tests/formal/counter_fv.v; prep -top counter_fv; async2sync; write_smt2 -wires $WORK/counter_fv.smt2" >/dev/null 2>&1 \
   && yosys-smtbmc -s yices -t 6 "$WORK/counter_fv.smt2" > "$WORK/smtbmc.log" 2>&1 \
   && grep -qi "pass" "$WORK/smtbmc.log"; then
    ok "yosys write_smt2 → yosys-smtbmc(yices)-t 6 ($WORK/smtbmc.log)"
else
    bad "smtbmc smoke(見 $WORK/smtbmc.log)"
fi
# sby 前端(BMC,yices)
guard sby,yices
if cp tests/formal/counter_fv.v tests/formal/counter_bmc_yices.sby "$WORK/" \
   && (cd "$WORK" && sby -f counter_bmc_yices.sby) >/dev/null 2>&1; then
    ok "sby BMC(yices)counter_fv PASS"
else
    bad "sby BMC smoke(見 $WORK/counter_bmc_yices/)"
fi
# yosys ENABLE_TCL:yosys -c 跑 Tcl 腳本
guard yosys
echo 'puts "YOSYS_TCL_OK"' > "$WORK/tcl_smoke.tcl"
if yosys -c "$WORK/tcl_smoke.tcl" 2>/dev/null | grep -q YOSYS_TCL_OK; then
    ok "yosys Tcl 介面(ENABLE_TCL)"
else
    bad "yosys Tcl smoke"
fi
# yosys ENABLE_PLUGINS:載入 eqy plugin
guard yosys,eqy
if yosys -p "plugin -i eqy_partition" >/dev/null 2>&1; then
    ok "yosys plugin 機制(ENABLE_PLUGINS,eqy_partition)"
else
    bad "yosys plugin 載入 smoke"
fi

echo "== icebox python 工具群 =="
guard yosys,nextpnr-ice40,icestorm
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
guard pypkgs,yosys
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
guard iverilog
if iverilog -o "$WORK/sim_vvp" tests/counter.v tests/counter_tb.v >/dev/null 2>&1 \
   && vvp "$WORK/sim_vvp" 2>/dev/null | grep -q PASS; then
    ok "iverilog/vvp counter sim"
else
    bad "iverilog/vvp counter sim"
fi
guard verilator
run "verilator lint"  verilator --lint-only tests/counter.v --top-module counter
if verilator --binary --timing -Mdir "$WORK/vbuild" -o simv \
      tests/counter.v tests/counter_tb.v --top-module tb_counter >/dev/null 2>&1 \
   && "$WORK/vbuild/simv" 2>/dev/null | grep -q PASS; then
    ok "verilator --binary counter sim"
else
    bad "verilator --binary counter sim"
fi

echo "== ngspice(SPICE 電路模擬)=="
guard ngspice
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
guard iverilog,pypkgs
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
guard pypkgs
# --cores-root 是主選項(須在 run 前);icarus = edalize 0.4 的 iverilog backend 名
if (cd "$WORK" && fusesoc --cores-root "$REPO_ROOT/tests" \
        run --target sim counter) > "$WORK/fusesoc.log" 2>&1 \
   && grep -q "^PASS" "$WORK/fusesoc.log"; then
    ok "fusesoc core 解析 → edalize → icarus 模擬(counter sim PASS)"
else
    bad "fusesoc e2e(見 $WORK/fusesoc.log)"
fi

echo "== openroad 自含性(vendored bzip2)=="
guard openroad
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

echo "== SERV 真設計基線(Phase 4):RV32E bit-serial CPU,~2.1kGE =="
guard yosys
# (1) generic 綜合:真 CPU 的 cell 基線(~3.7k cells,1163 DFFE)
if yosys -p "read_verilog tests/serv/rtl/*.v tests/serv/serv_pnr_top.v; synth -top serv_pnr_top -flatten; write_json $WORK/serv_generic.json" >/dev/null 2>&1 \
   && [ -s "$WORK/serv_generic.json" ]; then
    ok "yosys synth serv_pnr_top(SERV RV32E,$WORK/serv_generic.json)"
else
    bad "yosys synth serv(見 $WORK/serv_generic.json)"
fi
# (2) fusesoc 官方生態核心:serv_smoke core → icarus 執行 addi/add/sw 程式
guard pypkgs
if (cd "$WORK" && fusesoc --cores-root "$REPO_ROOT/tests" \
        run --target sim serv_smoke) > "$WORK/fusesoc_serv.log" 2>&1 \
   && grep -q "^PASS" "$WORK/fusesoc_serv.log"; then
    ok "fusesoc serv_smoke:SERV 執行程式(dbus 寫出 12 = x1+x2)"
else
    bad "fusesoc serv e2e(見 $WORK/fusesoc_serv.log)"
fi
# (3) ECP5 端到端(170 port bits → 85k CABGA756;25k/45k 無此 package)
guard nextpnr-ecp5,prjtrellis
if yosys -p "read_verilog tests/serv/rtl/*.v tests/serv/serv_pnr_top.v; synth_ecp5 -top serv_pnr_top -json $WORK/serv_ecp5.json" >/dev/null 2>&1 \
   && nextpnr-ecp5 --85k --package CABGA756 --json "$WORK/serv_ecp5.json" \
        --textcfg "$WORK/serv_ecp5.config" --lpf-allow-unconstrained >/dev/null 2>&1 \
   && ecppack --input "$WORK/serv_ecp5.config" --bit "$WORK/serv_ecp5.bit" >/dev/null 2>&1 \
   && [ -s "$WORK/serv_ecp5.bit" ]; then
    ok "SERV ECP5: synth_ecp5 → nextpnr-ecp5(85k CABGA756)→ ecppack"
else
    bad "SERV ECP5 e2e(見 $WORK/ 下產物)"
fi
# (4) asap7 綜合:hilomap 必帶 — abc 會不確定產生常數 concat(如 dbus 位址
#     低 2 位元),OpenROAD reader 把常數 net 標成 GROUND → detailed_route
#     拒絕(DRT-0305);hilomap 把常數映射成 TIEHI/TIELO cell(已入 fixture)
if yosys -p "read_verilog tests/serv/rtl/*.v tests/serv/serv_pnr_top.v; synth -top serv_pnr_top -flatten; dfflibmap -liberty tests/pnr/asap7_pnr_seq_ss.lib; abc -liberty tests/pnr/asap7_pnr_cells_ss.lib; hilomap -singleton -hicell TIEHIx1_ASAP7_75t_R H -locell TIELOx1_ASAP7_75t_R L; clean; write_verilog -noattr $WORK/serv_pnr_netlist.v" >/dev/null 2>&1 \
   && [ -s "$WORK/serv_pnr_netlist.v" ]; then
    ok "yosys asap7 綜合 SERV(dfflibmap+abc+hilomap,$WORK/serv_pnr_netlist.v)"
else
    bad "yosys asap7 綜合 SERV"
fi
# (5) STA:真 CPU netlist 的 FF→FF 時序路徑(asap7 trimmed lib)
guard opensta
cat > "$WORK/serv_sta.tcl" <<EOF
read_liberty $REPO_ROOT/tests/pnr/asap7_pnr_cells_ss.lib
read_liberty $REPO_ROOT/tests/pnr/asap7_pnr_seq_ss.lib
read_verilog $WORK/serv_pnr_netlist.v
link_design serv_pnr_top
create_clock -name clk -period 1000.0 {clk}
set_input_delay -clock clk 150 [get_ports {i_ibus_rdt* i_dbus_rdt* i_ibus_ack i_dbus_ack}]
set_output_delay -clock clk 150 [get_ports {o_ibus_* o_dbus_*}]
report_checks -path_delay max
EOF
if sta -no_splash -no_init -exit "$WORK/serv_sta.tcl" > "$WORK/serv_sta_report.txt" 2>&1 \
   && grep -q "slack" "$WORK/serv_sta_report.txt"; then
    ok "sta SERV:真 CPU netlist report_checks($WORK/serv_sta_report.txt)"
else
    bad "sta SERV(見 $WORK/serv_sta_report.txt)"
fi
# (6) P&R 端到端(與 counter gate 同構:最小化流程,不含 tapcell/PDN/repair_timing
#     → 1ns 對此映射 slack VIOLATED 屬預期,判準是流程跑通 + 產物)
guard openroad
if env REPO_ROOT="$REPO_ROOT" WORK_DIR="$WORK" \
        openroad -no_splash -no_init -exit tests/serv/pnr_serv_flow.tcl \
        > "$WORK/serv_pnr_flow.log" 2>&1; then
    ok "OpenROAD P&R SERV:floorplan→place→CTS→GRT→DRT(~950um2)"
else
    bad "OpenROAD P&R SERV(見 $WORK/serv_pnr_flow.log)"
fi
# (7) DRT 零 violation
if [ -f "$WORK/serv_drc.rpt" ] && [ ! -s "$WORK/serv_drc.rpt" ]; then
    ok "SERV DRT 零 violation"
else
    bad "SERV DRT violation(見 $WORK/serv_drc.rpt)"
fi
# (8) P&R 產物
if grep -qE "^COMPONENTS [1-9][0-9]* " "$WORK/serv_out.def" 2>/dev/null \
   && grep -q "slack" "$WORK/serv_pnr_flow.log" 2>/dev/null; then
    ok "SERV P&R 產物:DEF instance > 0 + report_checks"
else
    bad "SERV P&R 產物檢查(見 $WORK/)"
fi
# (9) cocotb:python TB 直接驅動 serv_rf_top 匯流排執行程式
#     COCOTB_RESOLVE_X=ZEROS:復位期間 X 讀值 → 0(見 TB 的 _int 註解)
guard iverilog,pypkgs
if iverilog -g2012 -o "$WORK/cocotb_serv.vvp" tests/serv/rtl/*.v >/dev/null 2>&1 \
   && MODULE=serv_cocotb_test TOPLEVEL=serv_rf_top TOPLEVEL_LANG=verilog \
        COCOTB_RESOLVE_X=ZEROS \
        PYTHONPATH="$SITE:$REPO_ROOT/tests/serv/cocotb" PYTHONHOME="$STAGE_ROOT" \
        LIBPYTHON_LOC="$LIBPYTHON" \
        vvp -M "$SITE/cocotb/libs" -m libcocotbvpi_icarus \
        "$WORK/cocotb_serv.vvp" > "$WORK/cocotb_serv.log" 2>&1 \
   && grep -qE "PASS=1 FAIL=0" "$WORK/cocotb_serv.log"; then
    ok "cocotb SERV:python TB 驅動 serv_rf_top 執行程式(x3=12,PASS=1)"
else
    bad "cocotb SERV e2e(見 $WORK/cocotb_serv.log)"
fi
# (10) formal:serv_alu bool 路徑的組合性質(真 CPU ALU 邏輯)
guard sby,yices
if cp tests/serv/rtl/serv_alu.v tests/serv/formal/serv_alu_fv.v \
        tests/serv/formal/serv_alu_yices.sby "$WORK/" \
   && (cd "$WORK" && sby -f serv_alu_yices.sby) >/dev/null 2>&1; then
    ok "sby SERV:serv_alu bool 路徑組合性質(yices)PASS"
else
    bad "sby SERV formal(見 $WORK/serv_alu/)"
fi

# == D1:RISC-V R0 組譯器(tools/rvasm.py;RV32I/E)→ SERV 執行 ================
# 純 python 工具,不依賴任何建置組件(python3 = boot 閉包,頂部已 assert);
# e2e gate 需 iverilog。fixture 契約見 tests/rvasm/README.md。
ASM_PY="$STAGE_ROOT/bin/python3 $REPO_ROOT/tools/rvasm.py"
# (1) 編碼金值:RV32I 全格式 vs 手推 spec 值(錨點 = serv_smoke_tb 真機金值 + ret)
if $ASM_PY tests/rvasm/enc-base.S -o "$WORK/rvasm-enc.hex" 2>"$WORK/rvasm-enc.err" \
   && diff -q tests/rvasm/enc-base.hex "$WORK/rvasm-enc.hex" >/dev/null; then
    ok "rvasm 編碼金值:RV32I 全格式 vs 手推 spec(enc-base)"
else
    bad "rvasm enc-base 金值(見 $WORK/rvasm-enc.err)"
fi
# (2) 偽指令展開(lui+addi 路徑/負數)+ 指示詞 + 稀疏 .org(@ 斷點)
if $ASM_PY tests/rvasm/expand.S -o "$WORK/rvasm-expand.hex" 2>"$WORK/rvasm-expand.err" \
   && diff -q tests/rvasm/expand.hex "$WORK/rvasm-expand.hex" >/dev/null; then
    ok "rvasm 偽指令展開/指示詞/稀疏 .org(expand)"
else
    bad "rvasm expand(見 $WORK/rvasm-expand.err)"
fi
# (3) 錯誤偵測:四例必敗(rv32e 暫存器面/未知指令/branch 超範/未定義符號)
rvasm_err_ok=0
for t in err-rv32e err-unknown err-range err-undef; do
    if [ "$t" = err-rv32e ]; then
        $ASM_PY --rv32e "tests/rvasm/$t.S" -o /dev/null 2>/dev/null || rvasm_err_ok=$((rvasm_err_ok+1))
    else
        $ASM_PY "tests/rvasm/$t.S" -o /dev/null 2>/dev/null || rvasm_err_ok=$((rvasm_err_ok+1))
    fi
done
if [ "$rvasm_err_ok" -eq 4 ]; then
    ok "rvasm 錯誤偵測:rv32e 超面/未知指令/branch 超範/未定義符號 全 exit 1"
else
    bad "rvasm 錯誤偵測:僅 $rvasm_err_ok/4 例正確拒組"
fi
# (4) e2e:SERV(RV32E bit-serial)實跑組譯產出 — 迴圈求和 1..5 + lui 常數,
#     dbus 寫出 0x100F @ 0(分支/負立即/往返跳躍在真 RTL 上驗證)
guard iverilog
if $ASM_PY tests/rvasm/serv_run.S -o "$WORK/serv_run.hex" \
   && iverilog -g2012 -o "$WORK/serv_run.vvp" -s tb_serv_run \
        -DHEX_PATH=\"$WORK/serv_run.hex\" \
        tests/serv/rtl/*.v tests/rvasm/serv_run_tb.v > "$WORK/serv_run_iverilog.log" 2>&1 \
   && vvp "$WORK/serv_run.vvp" > "$WORK/serv_run_vvp.log" 2>&1 \
   && grep -q "^PASS" "$WORK/serv_run_vvp.log"; then
    ok "rvasm e2e:SERV 實跑組譯產出(迴圈+lui → dbus 寫出 0x100F)"
else
    bad "rvasm e2e SERV(見 $WORK/serv_run_vvp.log)"
fi

# == E1:agentbench harness 骨架 selftest ======================================
# 十八斷言:good 解→PASS、bad 解→FAIL、run 無產物→validity FAIL、report 計數+依題視圖、
# check 污染檢查(乾淨→PASS/植入內容詞→抓到/結構詞預設不誤報、--strict 全收;2026-12-23)、feedback 回饋包洩漏邊界(outcome/assert
# 兩級:TB 原始碼/traceback/私有識別字不進)、run --rounds 迴圈(FAIL→回饋→PASS +
# AB1b 呼叫計數)、不吃回饋的 agent 兩輪仍 FAIL、diff A/B(PASS→FAIL = rc 1 / 自比零差)、
# sweep 逐題掃描(FAIL 不中斷 + 依題分數)、selfcheck agent 端自檢(編譯/lint 閘同判定/
# 自備 TB sim/private 路徑拒收/呼叫預算拒收)、相對 --roots 的 sweep 依賴源不失效、
# ADB 回饋政策、verify 對不存在的 solution 路徑 rc 2、metric 層、平台閘(platforms: 不含
# 本機 → SKIP rc 3 不計分且 agent 不執行;--allow-platform 照常)。
# demo taskpack + 契約見 tools/agentbench/README.md(題目轉錄 AB1b 未做)。
guard iverilog
if tools/agentbench/agentbench.sh selftest > "$WORK/agentbench-selftest.log" 2>&1; then
    ok "agentbench selftest:harness 十八斷言(good→PASS/bad→FAIL/run 無產物→FAIL/report+依題/check/feedback 洩漏邊界/feedback 失敗情境/rounds+AB1b/不吃回饋仍 FAIL/diff A-B/sweep/selfcheck/非 HDL 題預設 spice/相對 roots 依賴源/ADB 回饋政策/verify 路徑 rc 2/metric 層/平台閘)"
else
    bad "agentbench selftest(見 $WORK/agentbench-selftest.log)"
fi

# == AB5:私有題污染檢查(agentbench check)====================================
# taskpack 的 hidden/private 識別字(檔名 + verilog module 名)對 .agents/skills
# 全量 grep;零外洩才算綠 — 私有題不得進任何 skill / few-shot(§4.4;文件面
# 靠收題人工把關)。掃描面破損(無 pack/無識別字/無目標)= FAIL 不放行。
if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py check \
        > "$WORK/agentbench-check.log" 2>&1; then
    ok "agentbench check:AB5 污染 grep(taskpack 私有識別字 × .agents/skills 零外洩)"
else
    bad "agentbench check(見 $WORK/agentbench-check.log)"
fi

# == E4b:cocotb 2.0.1 variant(variant side-install,core pin 1.9.2 不動)======
# _variants/cocotb2 由 builder/cocotb2-variant.sh 產(PYTHONPATH 前綴切換;
# 跑法 = cocotb 2 runner API × icarus,與既有 cocotb gate 的 MODULE/env flow
# 對照 — 版本漂移鑑別的第一支標本,docs/cvdp-plan-v1.md §3)。
guard iverilog,cocotb2-variant
if (cd tests/cocotb2_variant \
    && COCOTB_SIM_DIR="$WORK/cocotb2-sim" \
       PYTHONPATH="$REPO_ROOT/_variants/cocotb2${PYTHONPATH:+:$PYTHONPATH}" \
       "$STAGE_ROOT/bin/python3" -m pytest test_min_cocotb2.py -q \
       > "$WORK/cocotb2-min.log" 2>&1) \
   && grep -q "1 passed" "$WORK/cocotb2-min.log"; then
    ok "cocotb2 variant:runner × icarus 最小 fixture(cocotb 2.0.1 + pytest 8.3.2)"
else
    bad "cocotb2 variant 最小 fixture(見 $WORK/cocotb2-min.log)"
fi

# == AB2/AB3/AB4:agentbench 三 verifier 對拍 gate(committed selftest 件)=====
# cocotb2 = demo 自含題(零 benchmark 依賴)good→PASS / bad→FAIL;orfs-sky130
# = AB3 自建題 good 配置三閘收斂(CLOSE gates=3/3)+ 白名單外拒收;ngspice-
# sky130 = ADB 轉錄題官方公開解 QA 件(5 電氣閘 × 15 PVT×VCM 點)+ starter 拒收。
guard iverilog,cocotb2-variant
ABD="$WORK/ab-gates"; mkdir -p "$ABD"
if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/demo/cocotb2-demo \
        tools/agentbench/taskpack/demo/cocotb2-demo/selftest/good.sv \
        --agent gate --results "$ABD" > "$ABD/c2-good.log" 2>&1 \
   && ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/demo/cocotb2-demo \
        tools/agentbench/taskpack/demo/cocotb2-demo/selftest/bad.sv \
        --agent gate --results "$ABD" > "$ABD/c2-bad.log" 2>&1; then
    # sweep 路徑(同 build 多跑、逐跑落 VCD):demo 題複製一份 + plusargs sweep ×10
    # (AB_SWEEPS 預設)— good 須 PASS tests=10;bad 須 FAIL、feedback 帶 ≥2 個失敗情境
    SW="$ABD/c2-sweep"; rm -rf "$SW"; mkdir -p "$SW"
    cp -R tools/agentbench/taskpack/demo/cocotb2-demo "$SW/pack"
    if ! "$STAGE_ROOT/bin/python3" - "$SW/pack/task.yaml" <<'EOF'
import sys
p = sys.argv[1]
s = open(p).read()
key = '    expect: "^PASS tests="\n'
assert s.count(key) == 1, "cocotb2-demo task.yaml 形態變了(sweep gate 接管點)"
open(p, "w").write(s.replace(key, key + '    plusargs: "N 1 3"\n'))
EOF
    then bad "cocotb2 sweep gate:task.yaml 接管失敗(後續 sweep 檢查一併失效)"; fi
    if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$SW/pack" \
           tools/agentbench/taskpack/demo/cocotb2-demo/selftest/good.sv \
           --agent gate --results "$ABD" > "$SW/good.log" 2>&1 \
       && ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$SW/pack" \
           tools/agentbench/taskpack/demo/cocotb2-demo/selftest/bad.sv \
           --agent gate --results "$ABD" > "$SW/bad.log" 2>&1; then
        rd="$(sed -n 's/^run dir: //p' "$SW/bad.log" | tail -1)"; rd="${rd:?}"
        rg="$(sed -n 's/^run dir: //p' "$SW/good.log" | tail -1)"; rg="${rg:?}"
        ntr="$(ls "${rd:?}/trace-cocotb2/" | wc -l | tr -d ' ')"
        "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py feedback "$SW/pack" "$rd" > "$SW/fb.md" 2>&1
        nctx="$(grep -c '^### ' "$SW/fb.md" || true)"
        if [ "$ntr" = 10 ] && [ "$nctx" -ge 2 ] && grep -q '^PASS tests=10 ' "${rg:?}/log-cocotb2.txt"; then
            ok "cocotb2 verifier:demo 題 good→PASS / bad→FAIL(AB2 同款機判路)+ sweep 路徑 ×10 逐跑落追蹤、feedback 失敗情境 ×$nctx"
        else
            bad "cocotb2 verifier sweep 路徑(追蹤 $ntr/10、情境 $nctx;見 $SW/)"
        fi
    else
        bad "cocotb2 verifier demo 對拍(見 $ABD/c2-good.log c2-bad.log $SW/)"
    fi
else
    bad "cocotb2 verifier demo 對拍(見 $ABD/c2-good.log c2-bad.log)"
fi

# == SL3-B:cid007 synth / lint 兩 verifier 對拍 gate(committed demo 題)=============
# cid007-synth = CVDP synth 面轉錄形(官方 synth.tcl 僅路徑前綴改寫;同一份 tcl 綜合
# before 快照 / agent 解,比最後一個 stat 區塊):good = 面積下降 → PASS / bad = 與起點
# 同 → 無改善 → FAIL。cid007-lint = 官方 verilator -Wall + lint_config.vlt:good 乾淨
# → PASS / bad 寬度截斷 → FAIL。bad 另斷言 class = tb-fail(harness-error 造成的 FAIL
# 不算過 — 那是 verifier 自己壞)。verdict 翻轉 = verifier 或工具鏈行為改變。
guard yosys
if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/demo/cid007-synth-demo \
        tools/agentbench/taskpack/demo/cid007-synth-demo/selftest/good.sv \
        --agent gate --results "$ABD" > "$ABD/c7s-good.log" 2>&1 \
   && ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/demo/cid007-synth-demo \
        tools/agentbench/taskpack/demo/cid007-synth-demo/selftest/bad.sv \
        --agent gate-bad --results "$ABD" > "$ABD/c7s-bad.log" 2>&1 \
   && "$STAGE_ROOT/bin/python3" - "$ABD/demo/cid007-synth-demo/gate-bad" <<'PYEOF'
import glob, json, sys
rjs = glob.glob(sys.argv[1] + "/*/result.json")
sys.exit(0 if len(rjs) == 1 and json.load(open(rjs[0])).get("class") == "tb-fail" else 1)
PYEOF
then
    ok "cid007-synth verifier:demo 題 good→PASS / bad(無改善)→FAIL(官方 synth.tcl before/after stats 對比)"
else
    bad "cid007-synth verifier demo 對拍(見 $ABD/c7s-good.log c7s-bad.log)"
fi

guard verilator
if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/demo/cid007-lint-demo \
        tools/agentbench/taskpack/demo/cid007-lint-demo/selftest/good.sv \
        --agent gate --results "$ABD" > "$ABD/c7l-good.log" 2>&1 \
   && ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/demo/cid007-lint-demo \
        tools/agentbench/taskpack/demo/cid007-lint-demo/selftest/bad.sv \
        --agent gate-bad --results "$ABD" > "$ABD/c7l-bad.log" 2>&1 \
   && "$STAGE_ROOT/bin/python3" - "$ABD/demo/cid007-lint-demo/gate-bad" <<'PYEOF'
import glob, json, sys
rjs = glob.glob(sys.argv[1] + "/*/result.json")
sys.exit(0 if len(rjs) == 1 and json.load(open(rjs[0])).get("class") == "tb-fail" else 1)
PYEOF
then
    ok "cid007-lint verifier:demo 題 good→PASS / bad→FAIL(verilator --lint-only -Wall + lint_config.vlt)"
else
    bad "cid007-lint verifier demo 對拍(見 $ABD/c7l-good.log c7l-bad.log)"
fi

guard orfs,pdk-sky130,klayout,openroad,yosys,magic
if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/sky130/gcd-floorplan \
        tools/agentbench/taskpack/sky130/gcd-floorplan/selftest/good \
        --agent gate --results "$ABD" > "$ABD/sky-good.log" 2>&1; then
    ok "orfs-sky130 verifier:gcd-floorplan good 配置三閘收斂(全流程+DRC0+WNS≥0)"
else
    bad "orfs-sky130 verifier good 配置(見 $ABD/sky-good.log)"
fi
if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/sky130/gcd-floorplan \
        tools/agentbench/taskpack/sky130/gcd-floorplan/selftest/bad \
        --agent gate --results "$ABD" > "$ABD/sky-bad.log" 2>&1 \
   && grep -q "INVALID_CONFIG" "$(ls -td "$ABD"/sky130/gcd-floorplan/gate/*/ | head -1)log-orfs-sky130.txt"; then
    ok "orfs-sky130 verifier:白名單外配置拒收(INVALID_CONFIG 即刻 FAIL)"
else
    bad "orfs-sky130 verifier 白名單閘(見 $ABD/sky-bad.log)"
fi

# rtlbenchls verifier = 官方評分器原文 + yosys 內建 read_slang(經 rtlbenchls-shim 濾掉 -m 外掛):
# 抽一題走 ab.py 官方路徑(正控 PASS)+ 同題官方校準負控必 FAIL(雙向;全數 603 題的雙向
# 自檢 = tools/make_rtlbenchls_taskpack.sh selftest)。管線斷掉時兩閘一起紅。
RBL="tools/agentbench/taskpack/rtlbenchls/t1.1.module.088080fd8603c2d1aa9a"
guard yosys
if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$RBL" "$RBL/selftest/good/design.v" \
        --agent gate --results "$ABD" > "$ABD/rbl-good.log" 2>&1 \
   && grep -q "^PASS" "$(ls -td "$ABD"/rtlbenchls/*/gate/*/ | head -1)log-rtlbenchls.txt"; then
    ok "rtlbenchls verifier:t1.1 抽樣題正控 PASS(官方評分器 + read_slang)"
else
    bad "rtlbenchls verifier 正控(見 $ABD/rbl-good.log)"
fi
# 注意:verifier 判 FAIL 時離開碼 = 1,不能用 `cmd && grep` 接(會被短路)→ 先落檔再對檔案判定
if "$STAGE_ROOT/bin/python3" tools/agentbench/rtlbenchls_verifier.py "$RBL" --control negative \
        > "$ABD/rbl-neg.log" 2>&1; [ $? -eq 1 ] && grep -q "^FAIL" "$ABD/rbl-neg.log"; then
    ok "rtlbenchls verifier:同題官方校準負控 FAIL(雙向鑑別力)"
else
    bad "rtlbenchls verifier 負控(見 $ABD/rbl-neg.log)"
fi

# ADB 判定層單元自檢(verifiers/adb/judge.py;純 python,不需模擬器):官方面積檢查的
# OK 行(以交付路徑開頭)不得誤判為結構違規、無行號的 checker 違規要計、gate 無結構閘
# 步驟時照 reward 判、trap 的零 reward → validity、Traceback → harness-error
if "$STAGE_ROOT/bin/python3" tools/agentbench/verifiers/adb/judge.py --selfcheck \
        > "$ABD/judge-selfcheck.log" 2>&1 && grep -q "斷言全過" "$ABD/judge-selfcheck.log"; then
    ok "ngspice-sky130 judge:判定層單元自檢(面積 OK 行不誤判 / 無行號違規 / trap 零 reward → validity)"
else
    bad "ngspice-sky130 judge 判定層自檢(見 $ABD/judge-selfcheck.log)"
fi

# ngspice `fft` 必須走 FFTW:官方 ADB verifier image 的 ngspice 連 libfftw3;無 FFTW 時走內建
# FFT,對乾淨正弦的峰值低估 ~8%、洩漏高 ~6×(實測 0.922 / 6.2e-4;FFTW = 0.9996 / 1.0e-4)→
# 頻譜類簽核不可比。1 MHz、1 V 正弦 10 週期、矩形窗:峰值 ∈ [0.99, 1.01]、10–100 MHz 洩漏 < 2e-4
guard ngspice
FFT="$WORK/fft-smoke"; mkdir -p "$FFT"
cat > "$FFT/fft.smoke.spi" <<'SPI'
* ngspice fft smoke: 1 MHz sine (amplitude 1 V), 10 cycles over 10 us, rectangular window
V1 in 0 SIN(0 1 1meg)
R1 in 0 1k
.control
set filetype=ascii
tran 5n 10u
linearize v(in)
set specwindow=none
fft v(in)
let m = mag(v(in))
meas sp peak MAX m FROM=0.9meg TO=1.1meg
meas sp leak MAX m FROM=10meg TO=100meg
echo FFT_PEAK=$&peak
echo FFT_LEAK=$&leak
quit
.endc
.end
SPI
"$STAGE_ROOT/bin/ngspice" -b "$FFT/fft.smoke.spi" > "$FFT/fft.log" 2>&1 || true   # 判定交給下面
fft_ok=0
"$STAGE_ROOT/bin/python3" - "$FFT/fft.log" > "$FFT/check.txt" 2>&1 <<'PY' && fft_ok=1
import re, sys
t = open(sys.argv[1]).read()
peak = float(re.search(r'^FFT_PEAK=(\S+)', t, re.M).group(1))
leak = float(re.search(r'^FFT_LEAK=(\S+)', t, re.M).group(1))
print('peak=%.5f leak=%.3g' % (peak, leak))
sys.exit(0 if 0.99 <= peak <= 1.01 and leak < 2e-4 else 1)
PY
if [ "$fft_ok" = 1 ]; then
    ok "ngspice fft 走 FFTW:正弦峰值 / 洩漏對拍($(cat "$FFT/check.txt");無 FFTW = 0.922 / 6.2e-4 不過)"
else
    bad "ngspice fft 非FFTW 行為或執行失敗(見 $FFT/fft.log、$FFT/check.txt)"
fi

guard ngspice,pdk-sky130
if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/adb/sky130-analog-input-mux-8to1-pvt \
        tools/agentbench/taskpack/adb/sky130-analog-input-mux-8to1-pvt/selftest/good \
        --agent gate --results "$ABD" > "$ABD/adb-good.log" 2>&1; then
    ok "ngspice-sky130 verifier:ADB mux 5 電氣閘全過(15 PVT×VCM 點,~60s)"
else
    bad "ngspice-sky130 verifier good(見 $ABD/adb-good.log)"
fi
if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/adb/sky130-ahuja-compensated-two-stage-load-range-pvt \
        tools/agentbench/taskpack/adb/sky130-ahuja-compensated-two-stage-load-range-pvt/selftest/good \
        --agent gate --results "$ABD" > "$ABD/adb-ahuja.log" 2>&1; then
    ok "ngspice-sky130 verifier:ADB ahuja OTA 8 電氣閘全過(4 階 fail-fast 簽核)"
else
    bad "ngspice-sky130 verifier ahuja good(見 $ABD/adb-ahuja.log)"
fi
if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/adb/sky130-analog-input-mux-8to1-pvt \
        tools/agentbench/taskpack/adb/sky130-analog-input-mux-8to1-pvt/public/starter/circuit.spi \
        --agent gate --results "$ABD" > "$ABD/adb-bad.log" 2>&1; then
    ok "ngspice-sky130 verifier:starter 空網表拒收(結構閘/模擬面 FAIL)"
else
    bad "ngspice-sky130 verifier starter 反例竟通過(見 $ABD/adb-bad.log)"
fi
# 官方結構閘(原文 check_circuit.py)逐題旗標在 private/gate.sh:mux 不允許理想元件 →
# 帶電阻的網表須被拒收,且分類 = validity(交付不符契約),不是 tb-fail
mkdir -p "$ABD/adb-struct"
cat > "$ABD/adb-struct/circuit.spi" <<'SPI'
* verify fixture:使用該題不允許的理想元件(R)→ 官方結構閘須拒收
.subckt input_mux_8to1 AVDD AVSS S<2> S<1> S<0> VIN<7> VIN<6> VIN<5> VIN<4> VIN<3> VIN<2> VIN<1> VIN<0> VO
R1 VO AVSS 1k
.ends
SPI
# run dir 取自 ab.py 自己印的最後一行(sed | tail -1:tail 不早退,無 SIGPIPE 競速 — 鐵則 5)
if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/adb/sky130-analog-input-mux-8to1-pvt "$ABD/adb-struct" \
        --agent gate --results "$ABD" > "$ABD/adb-struct.log" 2>&1 \
   && grep -q "INVALID_NETLIST: 官方結構閘不過" \
        "$(sed -n 's/^run dir: //p' "$ABD/adb-struct.log" | tail -1)/log-ngspice-sky130.txt"; then
    ok "ngspice-sky130 verifier:官方結構閘(理想元件不在允許清單)拒收 → validity"
else
    bad "ngspice-sky130 verifier 官方結構閘反例竟通過(見 $ABD/adb-struct.log)"
fi
# 平台閘:task.yaml `platforms:` 限定的題在非支援平台 = SKIP(rc 3、不計分、verifier 不跑);
# 支援平台照常評分(官方解 PASS)。非支援平台另驗 --allow-platform 強制評分 → 正控必 FAIL
# (= 產生器自檢的「限定仍成立」;竟 PASS = 限定過期,須從 adb_transcribe.py PLATFORM_ONLY 除名)
PLAT=tools/agentbench/taskpack/adb/sky130-high-psrr-bandgap-reference-pvt
prc=0
"$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$PLAT" "$PLAT/selftest/good" \
    --agent gate --results "$ABD" > "$ABD/adb-plat.log" 2>&1 || prc=$?
if [ "$prc" = 3 ] && grep -q "SKIP(platform 不支援" "$ABD/adb-plat.log"; then
    if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$PLAT" "$PLAT/selftest/good" \
            --agent gate-forced --results "$ABD" --allow-platform > "$ABD/adb-plat-forced.log" 2>&1; then
        ok "task.yaml 平台閘:非支援平台 SKIP(rc 3、不計分);--allow-platform 強制評分 → 正控 FAIL(限定仍成立)"
    else
        bad "平台限定題在非支援平台強制評分竟 PASS → 限定過期,從 PLATFORM_ONLY 除名(見 $ABD/adb-plat-forced.log)"
    fi
elif [ "$prc" = 0 ]; then
    ok "task.yaml 平台閘:支援平台照常評分(平台限定題官方解 PASS)"
else
    bad "task.yaml 平台閘異常(rc=$prc;見 $ABD/adb-plat.log)"
fi

# RTLLM:sim-iverilog + 前導源檔(private/ts.v = 官方 vcs -timescale=1ns/1ns 的等義)
if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/rtllm/up_down_counter \
        tools/agentbench/taskpack/rtllm/up_down_counter/selftest/good \
        --agent gate --results "$ABD" > "$ABD/rtllm-good.log" 2>&1; then
    ok "sim-iverilog 前導源檔:RTLLM 官方參考解 → PASS(timescale 前導 + self-checking TB)"
else
    bad "sim-iverilog 前導源檔(RTLLM good;見 $ABD/rtllm-good.log)"
fi
mkdir -p "$ABD/rtllm-stub"
echo '// stub' > "$ABD/rtllm-stub/stub.v"
if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/rtllm/up_down_counter "$ABD/rtllm-stub" \
        --agent gate --results "$ABD" > "$ABD/rtllm-bad.log" 2>&1; then
    ok "sim-iverilog 前導源檔:RTLLM stub 反例 FAIL(compile-error)"
else
    bad "sim-iverilog 前導源檔(RTLLM stub 竟通過;見 $ABD/rtllm-bad.log)"
fi

# VerilogEval:sim-iverilog + 隱藏前導源(private/ref.sv = 官方 RefModule;判準 =
# "Mismatches: 0 in N samples")。兩種任務形態(spec-to-rtl / code-complete)各抽一題
for vt in spec-001-zero cc-001-zero; do
    if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
            "tools/agentbench/taskpack/verilogeval/$vt" \
            "tools/agentbench/taskpack/verilogeval/$vt/selftest/good" \
            --agent gate --results "$ABD" > "$ABD/vev-$vt-good.log" 2>&1; then
        ok "sim-iverilog 隱藏參考解:VerilogEval $vt 官方參考解 → PASS(對隱藏 RefModule 等價)"
    else
        bad "sim-iverilog 隱藏參考解(VerilogEval $vt good;見 $ABD/vev-$vt-good.log)"
    fi
    mkdir -p "$ABD/vev-$vt-stub"
    echo '// stub' > "$ABD/vev-$vt-stub/stub.v"
    if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
            "tools/agentbench/taskpack/verilogeval/$vt" "$ABD/vev-$vt-stub" \
            --agent gate --results "$ABD" > "$ABD/vev-$vt-bad.log" 2>&1; then
        ok "sim-iverilog 隱藏參考解:VerilogEval $vt stub 反例 FAIL"
    else
        bad "sim-iverilog 隱藏參考解(VerilogEval $vt stub 竟通過;見 $ABD/vev-$vt-bad.log)"
    fi
done

# FVEval:fveval-pec(yosys/sby 無界等價證明:agent 斷言 ⇔ 隱藏參考斷言,兩方向蘊含)。
# 交付檔名固定 solution/assertion.sva → 正控 / 反例從 selftest/ 複製成該檔名再餵
# (verifier 的 cwd 是 rundir,taskpack 目錄由 AB_TB 反推)
FVT=tools/agentbench/taskpack/fveval/nl2sva_human_arbiter_10_arbiter_reverse_priority
for fk in good bad trivial; do
    mkdir -p "$ABD/fveval-$fk"
    if [ "$fk" = trivial ]; then echo 'assert (1);' > "$ABD/fveval-$fk/assertion.sva"
    else cp "$FVT/selftest/$fk.sva" "$ABD/fveval-$fk/assertion.sva"; fi
    # verify.sh 開 set -e:回傳碼一律經 if 取,不可直接接 $(cmd) / $?(反例 rc=1 會中止整支)
    if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$FVT" "$ABD/fveval-$fk" \
        --agent gate --results "$ABD" > "$ABD/fveval-$fk.log" 2>&1; then
        frc=0
    else
        frc=$?
    fi
    case "$fk:$frc" in
        good:0) ok "fveval-pec 形式等價:FVEval 官方參考斷言 → PASS(雙向蘊含證明)" ;;
        bad:0|trivial:0) bad "fveval-pec 形式等價(FVEval $fk 竟通過;見 $ABD/fveval-$fk.log)" ;;
        bad:*|trivial:*) ok "fveval-pec 形式等價:FVEval $fk 反例 FAIL(verifier 有鑑別力)" ;;
        *) bad "fveval-pec 形式等價(FVEval good rc=$frc;見 $ABD/fveval-good.log)" ;;
    esac
done

# CorrectBench:correctbench(交付 TB 對 golden DUT 必過 + 逐 mutant 與 golden TB 判決一致)。
# agent 交付的是 testbench;三種交付物從 selftest/ 複製成 solution/tb.v
CBT=tools/agentbench/taskpack/correctbench/notgate
for ck in good stub broken; do
    case "$ck" in good) cf=good_tb.v ;; stub) cf=stub_tb.v ;; broken) cf=stub_broken_tb.v ;; esac
    mkdir -p "$ABD/cb-$ck"
    cp "$CBT/selftest/$cf" "$ABD/cb-$ck/tb.v"
    if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$CBT" "$ABD/cb-$ck" \
        --agent gate --results "$ABD" > "$ABD/cb-$ck.log" 2>&1; then
        crc=0
    else
        crc=$?
    fi
    case "$ck:$crc" in
        good:0) ok "correctbench 判決:golden TB → PASS(Eval1 + Eval2 全 mutant 一致)" ;;
        stub:0|broken:0) bad "correctbench 判決($ck 竟通過;見 $ABD/cb-$ck.log)" ;;
        stub:*|broken:*) ok "correctbench 判決:$ck 反例 FAIL(verifier 有鑑別力)" ;;
        *) bad "correctbench 判決(good rc=$crc;見 $ABD/cb-good.log)" ;;
    esac
done

# HLS-Eval:hlscpp-run(C/C++ kernel 題 — 編譯 + 官方 self-checking TB 執行 rc==0;
# 上游 comparison kind = exit_code,不需 Vitis)。正控直接用 selftest/good
for ht in machsuite-bfs_bulk llm4pqc_benchmarks-kyber_ntt; do
    HT=tools/agentbench/taskpack/hls-eval/$ht
    if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$HT" "$HT/selftest/good" \
        --agent gate --results "$ABD" > "$ABD/hls-$ht-good.log" 2>&1; then
        ok "hlscpp-run:HLS-Eval $ht 官方參考解 → PASS(編譯 + self-checking TB)"
    else
        bad "hlscpp-run(HLS-Eval $ht good;見 $ABD/hls-$ht-good.log)"
    fi
    mkdir -p "$ABD/hls-$ht-stub"
    echo 'int main(void){return 0;}' > "$ABD/hls-$ht-stub/stub.c"
    if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$HT" "$ABD/hls-$ht-stub" \
        --agent gate --results "$ABD" > "$ABD/hls-$ht-bad.log" 2>&1; then
        ok "hlscpp-run:HLS-Eval $ht stub 反例 FAIL"
    else
        bad "hlscpp-run(HLS-Eval $ht stub 竟通過;見 $ABD/hls-$ht-bad.log)"
    fi
done

# FloorSet:floorset-cost(ICCAD 2026 contest 語義的開源重實作 — 硬約束 + HPWL/面積門檻 +
# soft violations)。交付檔名固定 solution/floorplan.json → selftest/*.json 複製成該檔名再餵
mkdir -p "$ABD/floorset-good" "$ABD/floorset-stub"
cp tools/agentbench/taskpack/floorset/lite-21/selftest/good.json "$ABD/floorset-good/floorplan.json"
cp tools/agentbench/taskpack/floorset/lite-21/selftest/stub.json "$ABD/floorset-stub/floorplan.json"
if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify tools/agentbench/taskpack/floorset/lite-21 \
        "$ABD/floorset-good" --agent gate --results "$ABD" > "$ABD/floorset-good.log" 2>&1; then
    ok "floorset-cost:官方參考擺放 → PASS(硬約束可行 + QoR 門檻)"
else
    bad "floorset-cost(FloorSet good;見 $ABD/floorset-good.log)"
fi
if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify tools/agentbench/taskpack/floorset/lite-21 \
        "$ABD/floorset-stub" --agent gate --results "$ABD" > "$ABD/floorset-stub.log" 2>&1; then
    ok "floorset-cost:stub 反例 FAIL"
else
    bad "floorset-cost(FloorSet stub 竟通過;見 $ABD/floorset-stub.log)"
fi
mkdir -p "$ABD/floorset-missing"
if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify tools/agentbench/taskpack/floorset/lite-120 \
        "$ABD/floorset-missing" --agent gate --results "$ABD" > "$ABD/floorset-missing.log" 2>&1; then
    ok "floorset-cost:缺交付(lite-120)反例 FAIL"
else
    bad "floorset-cost(FloorSet 缺交付竟通過;見 $ABD/floorset-missing.log)"
fi

# NetlistBench:netlistbench-oracle(重用上游官方 oracle:edit 題 = 網表 IR 比對、
# equivalence / recognition 題 = 標籤與結構識別)。兩種交付形態各抽一題,正控 + 空交付
for nbt in basic_compound_edit_sequence_12step__complex_compound_071 flat__1054__T3__42; do
    NBT=tools/agentbench/taskpack/netlistbench/$nbt
    if "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$NBT" "$NBT/selftest/good" \
            --agent gate --results "$ABD" > "$ABD/nb-$nbt-good.log" 2>&1; then
        ok "netlistbench-oracle:$nbt 官方參考解 → PASS"
    else
        bad "netlistbench-oracle($nbt good;見 $ABD/nb-$nbt-good.log)"
    fi
    nbf=$(ls "$NBT/selftest/good" | head -1)
    mkdir -p "$ABD/nb-$nbt-empty"
    : > "$ABD/nb-$nbt-empty/$nbf"
    if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$NBT" "$ABD/nb-$nbt-empty" \
            --agent gate --results "$ABD" > "$ABD/nb-$nbt-bad.log" 2>&1; then
        ok "netlistbench-oracle:$nbt 空交付反例 FAIL"
    else
        bad "netlistbench-oracle($nbt 空交付竟通過;見 $ABD/nb-$nbt-bad.log)"
    fi
done

# CVDP agentic / heavy:cvdp-agentic(官方 cocotb harness 的離線執行 — 交付疊合起始檔後跑
# 官方 pytest)。上游未釋出參考解 → 無正控;閘 = 起始檔原樣交付必 FAIL(且非 harness-error)
for vat in cvdp_agentic_phase_rotation_0015 cvdp_agentic_heavy_rvx_0002; do
    VAT=tools/agentbench/taskpack/cvdp_agentic/$vat
    mkdir -p "$ABD/va-$vat"
    cp -R "$VAT/public/." "$ABD/va-$vat/"
    rm -f "$ABD/va-$vat/"*.md
    if ! "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify "$VAT" "$ABD/va-$vat" \
            --agent gate --results "$ABD" > "$ABD/va-$vat.log" 2>&1; then
        if grep -q "gate: FAIL(cvdp-agentic=FAIL" "$ABD/va-$vat.log"; then
            ok "cvdp-agentic:$vat 起始檔交付 → FAIL(官方 harness 跑到測試;無正控,上游無參考解)"
        else
            bad "cvdp-agentic($vat 非 verifier 判定 FAIL;見 $ABD/va-$vat.log)"
        fi
    else
        bad "cvdp-agentic($vat 起始檔竟通過;見 $ABD/va-$vat.log)"
    fi
done

# == SL1:agentbench chaos / 收屍 / 拒收 / SIGPIPE 守護閘(4 支,<60s) ==========
# 自含離線 fixtures 在 tests/agentbench/;驗證監管者自保(killpg 整組收屍、
# SIGPIPE/BrokenPipeError 防護與 detail log 全量落盤)與拒收路徑(F3/F4)。
CH="$WORK/ab-chaos"; mkdir -p "$CH/tmp"
CHAOS_T0="$SECONDS"

# 跨平台殘留進程偵測:優先 pgrep -f(首字元 [...] 防匹配自身命令列);無 pgrep
# (如裸 Linux 容器未裝 procps)退回 stage python3 掃 /proc/[0-9]*/cmdline。
_find_orphan_procs() {
    local tok="$1"
    if command -v pgrep >/dev/null 2>&1; then
        local pat="[${tok:0:1}]${tok:1}"
        pgrep -f "$pat" 2>/dev/null || true
    elif [ -d /proc ]; then
        "$STAGE_ROOT/bin/python3" -c '
import glob, os, sys
tok = sys.argv[1]
me, parent = os.getpid(), os.getppid()
for p in glob.glob("/proc/[0-9]*/cmdline"):
    try:
        pid = int(p.split("/")[2])
        if pid in (me, parent):
            continue
        cmd = open(p, "rb").read().replace(b"\x00", b" ").decode("utf-8", "replace")
        if tok in cmd:
            print(pid, cmd.strip())
    except OSError:
        pass
' "$tok"
    fi
}

# (1) 掛死題 × 5s 預算 → 行程群組 SIGKILL 收屍(含孫代 vvp)+ class=timeout + 零殘留
guard iverilog
set +e
TMPDIR="$CH/tmp" tools/agentbench/agentbench.sh run \
    tests/agentbench/hang-vvp \
    --cmd 'mkdir -p solution && cp public/sl1_hang_dut.v solution/' \
    --agent chaos --results "$CH/g1" > "$CH/g1.log" 2>&1
g1_rc=$?
set -e
sleep 0.2
g1_orphans="$(_find_orphan_procs "tb_sl1_hang_sentinel")"
if [ "$g1_rc" -ne 0 ] \
   && [ -z "$g1_orphans" ] \
   && "$STAGE_ROOT/bin/python3" - "$CH/g1" <<'PYEOF'
import glob, json, os, sys
rjs = glob.glob(os.path.join(sys.argv[1], "**", "result.json"), recursive=True)
if len(rjs) != 1:
    sys.exit(1)
r = json.load(open(rjs[0]))
ms = r.get("metrics") or []
logp = os.path.join(os.path.dirname(rjs[0]), "log-sim-iverilog.txt")
logtxt = open(logp, errors="replace").read() if os.path.isfile(logp) else ""
ok = (
    r.get("overall") == "FAIL"
    and r.get("class") == "timeout"
    and len(ms) == 1
    and ms[0].get("class") == "timeout"
    and "行程群組已終止" in (ms[0].get("error") or "")
    and "SL1_HANG_VVP_STARTED" in logtxt
)
sys.exit(0 if ok else 1)
PYEOF
then
    ok "SL1 chaos(1/4)掛死收屍:hang-vvp × 5s 預算 → killpg 終止(class=timeout)+ 零殘留 vvp"
else
    bad "SL1 chaos(1/4)掛死收屍(rc=$g1_rc orphans=[$g1_orphans] 見 $CH/g1.log)"
fi

# (2) orfs-sky130 白名單負向對拍補缺:既有 selftest/bad 僅測單行未知變數名,此閘補測
#     三種注入越界形(合法行夾帶 $(shell)/非 export override/shell metachar)→ INVALID_CONFIG + class=validity
guard orfs
g2_ok=0
for kind in val-inject make-override shell-meta; do
    set +e
    "$STAGE_ROOT/bin/python3" tools/agentbench/ab.py verify \
        tools/agentbench/taskpack/sky130/gcd-floorplan \
        "tests/agentbench/orfs-bad-config/$kind" \
        --agent chaos --results "$CH/g2-$kind" > "$CH/g2-$kind.log" 2>&1
    g2_rc=$?
    set -e
    if [ "$g2_rc" -ne 0 ] \
       && "$STAGE_ROOT/bin/python3" - "$CH/g2-$kind" <<'PYEOF'
import glob, json, os, sys
rjs = glob.glob(os.path.join(sys.argv[1], "**", "result.json"), recursive=True)
if len(rjs) != 1:
    sys.exit(1)
r = json.load(open(rjs[0]))
ms = r.get("metrics") or []
logp = os.path.join(os.path.dirname(rjs[0]), "log-orfs-sky130.txt")
logtxt = open(logp, errors="replace").read() if os.path.isfile(logp) else ""
ok = (
    r.get("overall") == "FAIL"
    and r.get("class") == "validity"
    and len(ms) == 1
    and ms[0].get("class") == "validity"
    and float(ms[0].get("seconds", 999)) < 10.0
    and "INVALID_CONFIG:" in logtxt
)
sys.exit(0 if ok else 1)
PYEOF
    then
        g2_ok=$((g2_ok + 1))
    fi
done
if [ "$g2_ok" -eq 3 ]; then
    ok "SL1 chaos(2/4)config 越界拒收:orfs-sky130 三種注入形(shell/override/meta)→ INVALID_CONFIG + class=validity"
else
    bad "SL1 chaos(2/4)config 越界拒收:僅 $g2_ok/3 例正確拒收(見 $CH/g2-*.log)"
fi

# (3) stub 無合法副產物 → validity FAIL 且 verifier 一個都不跑(result.json:metrics=[] + 零 log-*.txt)
guard iverilog,cocotb2-variant
g3_ok=0
for case_id in nosol wrongext; do
    if [ "$case_id" = "nosol" ]; then
        g3_cmd='true'
    else
        g3_cmd='mkdir -p solution && echo bogus > solution/not_sv.txt'
    fi
    set +e
    tools/agentbench/agentbench.sh run \
        tools/agentbench/taskpack/demo/cocotb2-demo \
        --cmd "$g3_cmd" \
        --agent chaos --results "$CH/g3-$case_id" > "$CH/g3-$case_id.log" 2>&1
    g3_rc=$?
    set -e
    if [ "$g3_rc" -ne 0 ] \
       && "$STAGE_ROOT/bin/python3" - "$CH/g3-$case_id" <<'PYEOF'
import glob, json, os, sys
rjs = glob.glob(os.path.join(sys.argv[1], "**", "result.json"), recursive=True)
if len(rjs) != 1:
    sys.exit(1)
r = json.load(open(rjs[0]))
val = r.get("validity") or []
logs = glob.glob(os.path.join(os.path.dirname(rjs[0]), "log-*.txt"))
ok = (
    r.get("overall") == "FAIL"
    and r.get("class") == "validity"
    and r.get("metrics") == []
    and len(val) > 0
    and all(v.get("verdict") == "FAIL" for v in val)
    and float(r.get("budget", {}).get("wall", -1)) == 0.0
    and len(logs) == 0
)
sys.exit(0 if ok else 1)
PYEOF
    then
        g3_ok=$((g3_ok + 1))
    fi
done
if [ "$g3_ok" -eq 2 ]; then
    ok "SL1 chaos(3/4)stub 無副產物拒收:缺 solution/ 與錯副檔名 → validity FAIL + metrics=[] + 零 verifier 啟動"
else
    bad "SL1 chaos(3/4)stub 無副產物拒收:僅 $g3_ok/2 例成立(見 $CH/g3-*.log)"
fi

# (4) SIGPIPE 場景(`ab.py run ... | head -1` 早退斷管):監管者不崩潰、detail log 全量落盤
#     (220+ 行含首尾哨兵)、無產物路徑仍落 result.json、零殘留進程
guard iverilog
(
    set +e +o pipefail
    TMPDIR="$CH/tmp" "$STAGE_ROOT/bin/python3" -u tools/agentbench/ab.py run \
        tests/agentbench/sigpipe-log \
        --cmd 'mkdir -p solution && cp public/sl1_sigpipe_dut.v solution/' \
        --agent chaos --results "$CH/g4-pass" \
        2> "$CH/g4-pass.err" | head -1 > "$CH/g4-pass.head"
    ps=("${PIPESTATUS[@]}")
    printf '%s %s\n' "${ps[0]}" "${ps[1]}" > "$CH/g4-pass.rc"

    TMPDIR="$CH/tmp" "$STAGE_ROOT/bin/python3" -u tools/agentbench/ab.py run \
        tests/agentbench/sigpipe-log \
        --cmd 'true' \
        --agent chaos --results "$CH/g4-nosol" \
        2> "$CH/g4-nosol.err" | head -1 > "$CH/g4-nosol.head"
    ps=("${PIPESTATUS[@]}")
    printf '%s %s\n' "${ps[0]}" "${ps[1]}" > "$CH/g4-nosol.rc"
)
g4_orphans="$(_find_orphan_procs "tb_sl1_sigpipe")"
if [ -z "$g4_orphans" ] \
   && "$STAGE_ROOT/bin/python3" - "$CH" <<'PYEOF'
import glob, json, os, sys
ch = sys.argv[1]

# Case A: PASS 解遇 | head -1 早退 → ab.py rc=0、stderr 無 Traceback/BrokenPipe、
# result.json=PASS、log-sim-iverilog.txt 全量落盤(>=220 行含首尾哨兵)
rc_p = open(os.path.join(ch, "g4-pass.rc")).read().strip().split()
err_p = open(os.path.join(ch, "g4-pass.err"), errors="replace").read()
head_p = open(os.path.join(ch, "g4-pass.head"), errors="replace").read().splitlines()
rjs_p = glob.glob(os.path.join(ch, "g4-pass", "**", "result.json"), recursive=True)
if rc_p != ["0", "0"] or err_p.strip() or len(head_p) != 1 or len(rjs_p) != 1:
    sys.exit(1)
rp = json.load(open(rjs_p[0]))
log_p = open(os.path.join(os.path.dirname(rjs_p[0]), "log-sim-iverilog.txt"), errors="replace").read()
lines_p = log_p.splitlines()
ok_p = (
    rp.get("overall") == "PASS"
    and rp.get("class") == "pass"
    and "SL1_LOG_BEGIN" in log_p
    and "SL1_LOG_END count=220" in log_p
    and "PASS: sigpipe full log" in log_p
    and len(lines_p) >= 220
)

# Case B: 無產物 run 遇 | head -1 早退 → 第二行 print 不炸 BrokenPipeError,
# 仍完整走 _verify_pipeline 落盤 result.json(class=validity, metrics=[])
rc_n = open(os.path.join(ch, "g4-nosol.rc")).read().strip().split()
err_n = open(os.path.join(ch, "g4-nosol.err"), errors="replace").read()
rjs_n = glob.glob(os.path.join(ch, "g4-nosol", "**", "result.json"), recursive=True)
if len(rc_n) != 2 or rc_n[0] == "0" or rc_n[1] != "0" or err_n.strip() or len(rjs_n) != 1:
    sys.exit(1)
rn = json.load(open(rjs_n[0]))
ok_n = (
    rn.get("overall") == "FAIL"
    and rn.get("class") == "validity"
    and rn.get("metrics") == []
)

sys.exit(0 if (ok_p and ok_n) else 1)
PYEOF
then
    ok "SL1 chaos(4/4)SIGPIPE 守護:ab.py | head -1 早退斷管 → 無崩潰/detail log 全量落盤(220+行)/零殘留"
else
    bad "SL1 chaos(4/4)SIGPIPE 守護(orphans=[$g4_orphans] 見 $CH/g4-*.err $CH/g4-*.rc)"
fi
CHAOS_ELAPSED=$((SECONDS - CHAOS_T0))
echo "   [chaos-timing] SL1 4 gates elapsed ${CHAOS_ELAPSED}s (budget <60s)"

echo "== XLS HLS 前端(Phase 5):DSLX spec → GDS 全鏈 =="
guard xls
# mac16 = 16-bit MAC(wrap);spec 與 TB 在 tests/xls/,工具鏈動線與
# tools/xls2gds.sh 一致(此處逐步跑,失敗點更精確)
XW="$WORK/xls"; mkdir -p "$XW"
# (1) DSLX → IR → 優化 IR → combinational Verilog
if "$STAGE_ROOT/bin/ir_converter_main" \
        --dslx_stdlib_path="$STAGE_ROOT/share/xls/dslx/stdlib" \
        --top=mac16 tests/xls/spec/mac.x > "$XW/mac16.ir" \
   && "$STAGE_ROOT/bin/opt_main" "$XW/mac16.ir" > "$XW/mac16.opt.ir" \
   && "$STAGE_ROOT/bin/codegen_main" --generator=combinational --module_name=mac16 \
        --output_verilog_path="$XW/mac16.v" "$XW/mac16.opt.ir" >/dev/null 2>&1 \
   && grep -q 'module mac16' "$XW/mac16.v"; then
    ok "XLS:DSLX spec → IR → opt → combinational Verilog($XW/mac16.v)"
else
    bad "XLS HLS 前端(見 $XW/)"
fi
# (2) 生成 Verilog 的行為驗證:self-checking TB(黃金值 =(a*b+c) mod 2^16)
guard iverilog
if iverilog -g2012 -o "$XW/mac16.sim" "$XW/mac16.v" tests/xls/mac_tb.v \
   && vvp "$XW/mac16.sim" | grep -q 'MAC16_TB_ALL_PASS'; then
    ok "XLS mac16 行為驗證(iverilog self-checking TB,38 vectors)"
else
    bad "XLS mac16 模擬(見 $XW/mac16.sim)"
fi
# (3) asap7 綜合:-sv 讀 function;opt_clean -purge 清 function 展開殘留;
#     rename -enumerate:跳脫識別字元含 '/' 會讓 OpenROAD reader 炸;
#     尾端 hilomap — 常數 net 不映射成 tie cell 會被 detailed_route 拒絕(DRT-0305)
if yosys -p "read_verilog -sv $XW/mac16.v; synth -top mac16 -flatten; \
opt_clean -purge; rename -enumerate; \
dfflibmap -liberty tests/pnr/asap7_pnr_seq_ss.lib; \
abc -liberty tests/pnr/asap7_pnr_cells_ss.lib; \
hilomap -singleton -hicell TIEHIx1_ASAP7_75t_R H -locell TIELOx1_ASAP7_75t_R L; \
clean; write_verilog -noattr $XW/mac16_synth.v" >/dev/null 2>&1 \
   && [ -s "$XW/mac16_synth.v" ]; then
    ok "yosys asap7 綜合 XLS mac16(-sv+opt_clean+rename+hilomap)"
else
    bad "yosys 綜合 XLS mac16"
fi
# (4) OpenROAD P&R(組合邏輯:無 CTS/SDC)→ routed DEF + 零 DRC
guard openroad
if WORK_DIR="$XW" REPO_ROOT="$REPO_ROOT" \
        NETLIST="$XW/mac16_synth.v" TOP=mac16 \
        DRC_RPT="$XW/mac16_drc.rpt" DEF_OUT="$XW/mac16_out.def" \
        "$STAGE_ROOT/bin/openroad" -no_init -exit tests/xls/pnr_comb_flow.tcl \
        > "$XW/pnr.log" 2>&1 \
   && [ -s "$XW/mac16_out.def" ] \
   && { [ ! -s "$XW/mac16_drc.rpt" ]; }; then
    ok "OpenROAD P&R XLS mac16(routed DEF,零 DRC violation)"
else
    bad "OpenROAD P&R XLS mac16(見 $XW/pnr.log)"
fi
# (5) GDSII 產出:非空 + 頭尾記錄合法(HEADER v6 / ENDLIB)
if "$STAGE_ROOT/bin/python3" "$REPO_ROOT/tools/def2gds.py" --cell-name=mac16 \
        tests/pnr/asap7_tech_1x_201209.lef "$XW/mac16_out.def" "$XW/mac16.gds" \
        > "$XW/gds.log" 2>&1 \
   && [ -s "$XW/mac16.gds" ] \
   && [ "$(head -c 4 "$XW/mac16.gds" | od -An -tx1 | tr -d ' \n')" = "00060002" ] \
   && [ "$(tail -c 4 "$XW/mac16.gds" | od -An -tx1 | tr -d ' \n')" = "00040400" ]; then
    ok "GDSII tap-out($XW/mac16.gds,routed DEF → GDS;$(wc -c < "$XW/mac16.gds") bytes)"
else
    bad "GDS 產出(見 $XW/gds.log)"
fi

# ======================= Phase 6:物理驗證閉環(Magic / netgen)=======================
# GDS 不再是終點:版圖 → DRC → 萃取 → SPICE → netgen LVS → GDS 寫出再讀回。
# 用 Magic 內建 SCMOS tech(tests/physver/),不依賴 PDK — 驗的是工具鏈閉環本身
PV="$WORK/physver"; mkdir -p "$PV"
cp tests/physver/nfet_draw.tcl tests/physver/nfet_flow.tcl tests/physver/nfet_bad.tcl \
   tests/physver/nfet_sch.spice tests/physver/nfet_sch_wrong.spice tests/physver/lvs.tcl "$PV/"
guard magic; run "magic"       magic --version
guard netgen; run "netgen-lvs" netgen-lvs -batch --version
guard magic,netgen
# (1) 乾淨版圖:DRC 0 違規類
# ⚠️ 這些 run 子 shell 是「裸呼叫」:工具崩潰(nonzero exit)在 set -e 下會殺死整個
#    verify 而不是判 bad — 判定一律走下面的 grep,故加 || true(2026-12-13 Linux
#    docker run #9 實證:tclmagic.so gzopen 崩潰直接終結 verify)
cat "$PV/nfet_draw.tcl" "$PV/nfet_flow.tcl" > "$PV/clean.in"
( cd "$PV" && magic -dnull -noconsole < clean.in > clean.log 2>&1 ) || true
if grep -q "^DRC_TYPES=0$" "$PV/clean.log"; then
    ok "Magic DRC:SCMOS nfet 版圖零違規(drc check + listall)"
else
    bad "Magic DRC 乾淨版圖(見 $PV/clean.log)"
fi
# (2) 萃取 → SPICE:一顆 nfet
if grep -q "^device mosfet nfet" "$PV/nfet_cell.ext" 2>/dev/null && grep -q "^M[0-9]" "$PV/nfet.spice" 2>/dev/null; then
    ok "Magic 萃取 + ext2spice(.ext 一顆 nfet → SPICE 網表)"
else
    bad "Magic 萃取/ext2spice(見 $PV/clean.log)"
fi
# (3) GDS 讀回:flow 已刪 .mag/.ext,只從 GDS 重建 → 萃出的電晶體必來自 GDS
if [ "$(grep -c "^device mosfet" "$PV/nfet_cell.ext" 2>/dev/null)" = "1" ]; then
    ok "GDS 寫出 → 讀回(gds write/read,重建後再萃取得同一顆 nfet;$(wc -c < "$PV/nfet_cell.gds" | tr -d ' ') bytes)"
else
    bad "GDS 讀回(見 $PV/clean.log)"
fi
# (4)(5) netgen LVS:版圖網表 vs 原理圖 — 正確要比對成功、錯誤網表必須被拒
( cd "$PV" && LVS_SCH=nfet_sch.spice LVS_LOG=lvs.log netgen-lvs -batch source lvs.tcl > lvs.out 2>&1 ) || true
if grep -q "Netlists match uniquely" "$PV/lvs.log" 2>/dev/null \
   && grep -q "Final result: Circuits match uniquely" "$PV/lvs.log"; then
    ok "netgen LVS:版圖網表 = 原理圖(Netlists match uniquely;ports 與屬性皆符)"
else
    bad "netgen LVS 正向比對(見 $PV/lvs.out / lvs.log)"
fi
( cd "$PV" && LVS_SCH=nfet_sch_wrong.spice LVS_LOG=lvs_wrong.log netgen-lvs -batch source lvs.tcl > lvs_wrong.out 2>&1 ) || true
if grep -q "Netlists do not match" "$PV/lvs_wrong.log" 2>/dev/null; then
    ok "netgen LVS 負向:串聯兩顆的原理圖被拒(比對有鑑別力)"
else
    bad "netgen LVS 負向比對(見 $PV/lvs_wrong.out)"
fi
# (6) DRC 負向:2λ 間距(規則 ≥3λ)必須被抓到
#    (在子目錄跑:負向版圖的萃取會覆寫 nfet.spice/.ext,不可污染上面的 LVS 產物)
PVB="$PV/bad"; mkdir -p "$PVB"
cat "$PV/nfet_bad.tcl" "$PV/nfet_flow.tcl" > "$PVB/bad.in"
( cd "$PVB" && magic -dnull -noconsole < bad.in > bad.log 2>&1 ) || true
if [ "$(grep "^DRC_TYPES=" "$PVB/bad.log" | cut -d= -f2)" -gt 0 ] 2>/dev/null \
   && grep -q "^DRC_WHY: Diffusion spacing must be at least 3" "$PVB/bad.log"; then
    ok "Magic DRC 負向:2λ diffusion 間距被抓到(偵測有鑑別力)"
else
    bad "Magic DRC 負向(見 $PVB/bad.log)"
fi

# ======================= Phase 8:Ibex 基線(RV32IMC,現代 SystemVerilog)=========
# 第二個真設計基線:壓力測試 SV 前端。實例名 u_ibex_core、暫存器檔外接等
# 細節見 tests/ibex/tb_ibex_core.sv 檔頭;檔案清單 = tests/ibex/ibex_core.f
IW="$WORK/ibex"; mkdir -p "$IW"
IBEX_SRC="$REPO_ROOT/vendor/src/ibex"
IBEX_PRIM="$IBEX_SRC/vendor/lowrisc_ip/ip"
IBEX_INC="-I$IBEX_SRC/rtl -I$IBEX_PRIM/prim/rtl -I$IBEX_PRIM/prim_generic/rtl -I$IBEX_SRC/vendor/lowrisc_ip/dv/sva"
IBEX_FILES=$(grep -v "^#" "$REPO_ROOT/tests/ibex/ibex_core.f" | sed "s#^#$REPO_ROOT/#" | tr '\n' ' ')
guard verilator
if ( cd "$IW" && verilator --lint-only -Wno-fatal $IBEX_INC $IBEX_FILES \
        "$REPO_ROOT/tests/ibex/tb_ibex_core.sv" --top-module tb_ibex_core > lint.log 2>&1 ) \
   && ! grep -q "^%Error" "$IW/lint.log"; then
    ok "Verilator lint Ibex core + TB(現代 SV:package 限定型別、interface struct;0 error)"
else
    bad "Verilator lint Ibex(見 $IW/lint.log)"
fi
# verilator 的 -j 上限 16,且 5.x 要寫成 "-j N"(帶空格;"-j18"/"-j16" 皆報 Invalid option)
# ⚠️ set -e 下不可寫 `[ … ] && …` 單行:NPROC ≤ 16 時條件為假 → 整個 verify 被殺
#    (與 common.sh bash3.2 GROUPS 教訓同類;用 if 形式)
IJ=$NPROC
if [ "$IJ" -gt 16 ]; then IJ=16; fi
if ( cd "$IW" && verilator --binary -j "$IJ" -O1 --timing -Wno-fatal $IBEX_INC $IBEX_FILES \
        "$REPO_ROOT/tests/ibex/tb_ibex_core.sv" --top-module tb_ibex_core > build.log 2>&1 ) \
   && ( cd "$IW" && ./obj_dir/Vtb_ibex_core > sim.log 2>&1 ) \
   && grep -q "^IBEX_PASS=1 " "$IW/sim.log"; then
    ok "Ibex 執行程式:RV32I 加法 → store 寫出 42(Verilator --binary,$(grep -o 'after [0-9]* cycles' "$IW/sim.log"))"
else
    bad "Ibex 執行程式(見 $IW/build.log / sim.log)"
fi

# yosys 內建 sv-elab(read_slang;v0.71 起):Ibex 的綜合路徑 — 0.44 的內建 Verilog
# 前端在 ibex_alu.sv:10(套件限定型別)即炸;決定紀錄與旗標對照 = docs/sv-frontend.md
guard yosys
if yosys -p "read_slang --top ibex_core $IBEX_INC $IBEX_FILES; synth -top ibex_core; stat" \
        > "$IW/slang_synth.log" 2>&1 \
   && grep -q "^=== ibex_core ===$" "$IW/slang_synth.log" \
   && grep -qE "^ +[0-9]+ cells$" "$IW/slang_synth.log"; then
    ok "yosys read_slang 綜合 Ibex(RV32IMC → generic netlist,$(grep -E '^ +[0-9]+ cells$' "$IW/slang_synth.log" | head -1 | tr -d ' ') from stat)"
else
    bad "yosys read_slang 綜合 Ibex(見 $IW/slang_synth.log)"
fi

# ============ Phase 7:ORFS 相容層 + sky130(KLayout / GDS / DRC / LVS)============
# ORFS(share/orfs)+ volare sky130(share/pdk/sky130)+ klayout shim 三組件合流:
# ORFS 內建設計(sky130hd/gcd)以本 suite 的 yosys/openroad/klayout 跑完
# synth → P&R → GDS,再以 Magic(DRC)與 netgen(LVS)對 sky130A 做 signoff。
# work 全落在 $OW(WORK_HOME),不汙染 stage;e2e ~3-5 min(verify 最重的一項)。
guard expat,klayout
run "klayout shim -v(KLayout 0.30.14 wheel + batch 介面)" klayout -v

guard orfs,pdk-sky130,klayout,openroad,yosys,magic,netgen
OW="$WORK/orfs"; mkdir -p "$OW"
OF="$STAGE_ROOT/share/orfs/flow"
# 結果樹全部導向 WORK_HOME(ORFS 的 WORK_HOME 契約)— stage share/orfs 只放腳本,
# 驗證不在 stage 內寫任何產物(鐵則 2:stage 樹共用)
export YOSYS_EXE="$STAGE_ROOT/bin/yosys" OPENROAD_EXE="$STAGE_ROOT/bin/openroad"
export OPENSTA_EXE="$STAGE_ROOT/bin/sta"
export KLAYOUT_CMD="$STAGE_ROOT/bin/klayout" KLAYOUT_EXE="$STAGE_ROOT/bin/klayout"
export PDK_ROOT="$STAGE_ROOT/share/pdk"
# ⚠️ goal 位置吃不到 makefile 變數(make 在讀 makefile 前就展開命令列目標)→
# 6_final.cdl 用 WORK_HOME 下的絕對路徑指名(make all/gds 先寫盤,byproduct 時序安全)
if ( cd "$OF" && WORK_HOME="$OW" make DESIGN_CONFIG=designs/sky130hd/gcd/config.mk \
        all gds "$OW/results/sky130hd/gcd/base/6_final.cdl" ) > "$OW/flow.log" 2>&1; then
    ok "ORFS e2e:sky130hd/gcd 以套件工具鏈跑完 synth→P&R→GDS→CDL(make all gds + 6_final.cdl)"
else
    bad "ORFS e2e sky130hd/gcd(見 $OW/flow.log)"
fi
# GDS 讀回(klayout.db;對 ORFS 產物本身,非 fixture)
GDS="$OW/results/sky130hd/gcd/base/6_final.gds"
if [ -f "$GDS" ] \
   && "$STAGE_ROOT/bin/python3" "$REPO_ROOT/tests/orfs/gds_readback.py" "$GDS" gcd 50 10 \
        > "$OW/gds_read.log" 2>&1; then
    ok "klayout.db 讀回 ORFS GDS($(grep -o 'top=gcd cells=[0-9]* layers=[0-9]*' "$OW/gds_read.log"))"
else
    bad "klayout.db 讀回 ORFS GDS(見 $OW/gds_read.log)"
fi
# Magic DRC(sky130A 全規則;26Q4 ORFS 自己的 DRC 走 klayout deck,需 CLI = B5 缺口)
if ( cd "$OW" && GDS_FILE="$GDS" \
        PDK_TECH="$PDK_ROOT/sky130/sky130A/libs.tech/magic/sky130A.tech" TOP=gcd \
        magic -T "$PDK_ROOT/sky130/sky130A/libs.tech/magic/sky130A.tech" \
        -dnull -noconsole < "$REPO_ROOT/tests/orfs/signoff_drc.tcl" > drc.log 2>&1 ) \
   && grep -q "^DRC-VIOLATIONS: 0$" "$OW/drc.log"; then
    ok "Magic DRC(sky130A):ORFS routed GDS 零違規"
else
    bad "Magic DRC sky130A(見 $OW/drc.log)"
fi
# netgen LVS(gate 級;配方見 tests/orfs/lvs_prep.py 的註解 — 裝置級為已知限制)
if ( cd "$OW" && GDS_FILE="$GDS" \
        PDK_TECH="$PDK_ROOT/sky130/sky130A/libs.tech/magic/sky130A.tech" TOP=gcd \
        magic -T "$PDK_ROOT/sky130/sky130A/libs.tech/magic/sky130A.tech" \
        -dnull -noconsole < "$REPO_ROOT/tests/orfs/signoff_extract.tcl" > extract.log 2>&1 ) \
   && "$STAGE_ROOT/bin/python3" "$REPO_ROOT/tests/orfs/lvs_prep.py" \
        "$OW/gcd.spice" "$OW/results/sky130hd/gcd/base/6_final.cdl" \
        "$PDK_ROOT/sky130/sky130A/libs.ref/sky130_fd_sc_hd/cdl/sky130_fd_sc_hd.cdl" \
        "$OW" >> "$OW/lvs_prep.log" 2>&1 \
   && ( cd "$OW" && LVS_LAY="$OW/gcd_bb.spice" LVS_SCH="$OW/gate_nb.cdl" TOP=gcd \
        PDK_NETGEN_SETUP="$PDK_ROOT/sky130/sky130A/libs.tech/netgen/sky130A_setup.tcl" \
        LVS_LOG="$OW/lvs.log" \
        netgen-lvs -batch source "$REPO_ROOT/tests/orfs/signoff_lvs.tcl" > lvs.out 2>&1 ) \
   && grep -q "Netlists match uniquely" "$OW/lvs.out" "$OW/lvs.log" 2>/dev/null; then
    ok "netgen LVS(sky130A):ORFS 版圖萃取 vs gate 網表 — Netlists match uniquely"
else
    bad "netgen LVS sky130A(見 $OW/lvs.out / lvs_prep.log / extract.log)"
fi

# ============ Phase 7b:external pdk-ihp 完整性(**integrity only**;tools/ihp-integrity.sh)============
# 本 repo 尚無 IHP 消費者(沒有 IHP flow / builder)。主張只有一件事,與 eda-cad-builder-rust 的 G6 相同:
# repo 內容與它自己宣告的 hash 一致 — I1 pdk.sha256 11/11、I2 samples/first-chip/expected.json files、I3 清單 11 列。
# expected.json 是 RustEDA first-chip 整份(跨 ihp / sky130 兩個 PDK repo):sky130.design.json 隨 sibling
# pdk-sky130 出貨,工具只在 sibling 以**同一 hash** pin 它時豁免(列名豁免,不是「不存在就算」)。
# 第二個閘 = 同一工具的正控 + 負控 5 項(每個負控先斷言壞形存在、再斷言必紅且原因正確)。
ihp_rd="$(mktemp -d "${TMPDIR:-/tmp}/ihp-integrity.XXXXXX")"
if IHP_SIBLING_EXPECTED="$REPO_ROOT/vendor/external/pdk-sky130/rusteda-e7a6777d/samples/first-chip/expected.json" \
       tools/ihp-integrity.sh > "${ihp_rd:?}/log-ihp-integrity.txt" 2>&1; then
    ok "pdk-ihp 完整性(integrity only):pdk.sha256 11/11 + expected.json files + 清單 11 列(本 repo 尚無 IHP 消費者)"
else
    bad "pdk-ihp 完整性(integrity only)— 見 ${ihp_rd}/log-ihp-integrity.txt"
fi
if IHP_SIBLING_EXPECTED="$REPO_ROOT/vendor/external/pdk-sky130/rusteda-e7a6777d/samples/first-chip/expected.json" \
       tools/ihp-integrity.sh --selftest > "${ihp_rd:?}/log-ihp-integrity-negctl.txt" 2>&1; then
    ok "pdk-ihp 完整性負控 5 項全紅(PDK 檔 / sample 竄改 / 清單縮水 / sample 移除 / sibling hash 不符)"
else
    bad "pdk-ihp 完整性負控未全紅 — 見 ${ihp_rd}/log-ihp-integrity-negctl.txt"
fi

# ============ Phase 9:I2C master IP(手寫 RTL 與 XLS/DSLX 兩個前端;契約 = tests/i2c/README.md)============
# 快閘:sim(iverilog / Verilator / cocotb)+ 模擬負控 + 形式性質 + 形式負控 + sv≡xls 等價證明
# + 等價負控。GDS 簽核(flow / DRC / LVS / WNS)每個變體 3–5 min,走 regression e2e/i2c-{sv,xls}-gds。
# 兩個 kernel 對所有狀態/輸入等價(formal/equiv.sh),所以性質與模擬證據在兩個變體之間互為旁證。
echo "== Phase 9:I2C master IP:spec → RTL(sv|xls)→ 等價證明 → 形式性質 =="
guard iverilog,verilator,pypkgs,sby,yices,xls
IW="$WORK/i2c"; rm -rf "$IW"; mkdir -p "$IW"
if tests/i2c/run_sim.sh sv "$IW/sv" > "$IW/run-sv.log" 2>&1 && [ "$(grep -c '^GATE .*: PASS' "$IW/run-sv.log")" -eq 4 ]; then
    ok "I2C sv:lint -Wall + iverilog TB + Verilator TB + cocotb T1-T12($(grep -oE '^PASS checks=[0-9]+' "$IW/sv/iverilog.log" | head -1))"
else
    bad "I2C sv sim gates(見 $IW/run-sv.log)"
fi
if tests/i2c/tb/negctl.sh sv "$IW/negctl-sv" > "$IW/negctl-sv.log" 2>&1 && [ "$(grep -c 'iverilog=RED cocotb=RED' "$IW/negctl-sv.log")" -eq 4 ]; then
    ok "I2C sv:模擬負控 4 項全紅(ACK 極性 / 無 STOP / 半 tLOW / SDA 毛刺 × iverilog + cocotb)"
else
    bad "I2C sv 模擬負控(見 $IW/negctl-sv.log)"
fi
if tests/i2c/formal/props.sh "$IW/props-sv" sv > "$IW/props-sv.log" 2>&1 && grep -Eq '^PROPS sv: PROVEN \(' "$IW/props-sv.log"; then
    ok "I2C sv:形式性質 P1-P8 sby k-induction 證明($(grep -oE '[0-9]+ asserts' "$IW/props-sv.log"))"
else
    bad "I2C sv 形式性質(見 $IW/props-sv.log)"
fi
if tests/i2c/formal/negctl.sh sv "$IW/fnegctl-sv" > "$IW/fnegctl-sv.log" 2>&1 && [ "$(grep -c ' RED ' "$IW/fnegctl-sv.log")" -eq 4 ]; then
    ok "I2C sv:形式負控 4 項全紅(SDA 毛刺 / 無 2-cycle 低相位下限 / SCL 卡住 / DIVIDER 可寫)"
else
    bad "I2C sv 形式負控(見 $IW/fnegctl-sv.log)"
fi
if tests/i2c/run_sim.sh xls "$IW/xls" > "$IW/run-xls.log" 2>&1 && [ "$(grep -c '^GATE .*: PASS' "$IW/run-xls.log")" -eq 4 ]; then
    ok "I2C xls:DSLX spec → XLS → Verilog → 同一套 lint/iverilog/Verilator/cocotb 綠($(grep -oE '^PASS checks=[0-9]+' "$IW/xls/iverilog.log" | head -1))"
else
    bad "I2C xls sim gates(見 $IW/run-xls.log)"
fi
if tests/i2c/xls/negctl.sh "$IW/xnegctl" > "$IW/xnegctl.log" 2>&1 && [ "$(grep -c 'iverilog=RED cocotb=RED' "$IW/xnegctl.log")" -eq 4 ]; then
    ok "I2C xls:DSLX 規格注入 4 項故障全紅 × iverilog + cocotb"
else
    bad "I2C xls 模擬負控(見 $IW/xnegctl.log)"
fi
if tests/i2c/formal/props.sh "$IW/props-xls" xls > "$IW/props-xls.log" 2>&1 && grep -Eq '^PROPS xls: PROVEN \(' "$IW/props-xls.log"; then
    ok "I2C xls:同一組形式性質在 XLS 產生的 kernel 上證明"
else
    bad "I2C xls 形式性質(見 $IW/props-xls.log)"
fi
# 狀態行必須錨定行首比對:「NOT PROVEN (」含子字串「PROVEN (」,子字串比對會讓正向閘恆綠
# (2026-12-23 等價負控閘抓到);負控只認 miter 的實際反例行,不認 setup 失敗。
if tests/i2c/formal/equiv.sh "$IW/equiv" > "$IW/equiv.log" 2>&1 && grep -q '^EQUIV sv=xls: PROVEN (' "$IW/equiv.log"; then
    ok "I2C sv ≡ xls:手寫 kernel 與 XLS kernel 對所有狀態/輸入等價(sby k-induction)"
else
    bad "I2C 等價證明(見 $IW/equiv.log)"
fi
erc=0   # 預期非零 rc:用 || 接住,不然 errexit 在這裡殺掉整個 verify(2026-12-24 capture EXIT=1 的原因)
tests/i2c/formal/equiv.sh "$IW/equiv-negctl" "$IW/xnegctl/mut-nack-pol/spec/i2c_next.x" > "$IW/equiv-negctl.log" 2>&1 || erc=$?
if [ "$erc" -ne 0 ] && grep -q '^EQUIV sv=xls: NOT PROVEN' "$IW/equiv-negctl.log" \
   && grep -q "Assert failed in equiv_miter" "$IW/equiv-negctl/equiv.log"; then
    ok "I2C 等價負控:DSLX 規格改一個 ACK 極性即 NOT PROVEN(miter 反例)"
else
    bad "I2C 等價負控(見 $IW/equiv-negctl.log)"
fi

echo "== summary: $pass pass, $fail fail, $skip skip =="
if [ "$fail" -ne 0 ]; then exit 1; fi
# 全量建置(marker 缺席 = 全建或 P3a 前的舊 stage)→ SKIP 必須為 0(守衛誤傷在此現形)
if [ ! -f "$MARKER" ] && [ "$skip" -ne 0 ]; then
    note_fail "全量模式出現 $skip 個 SKIP(NEEDS 守衛誤傷?)"
    echo "FAIL: 全量模式出現 $skip 個 SKIP(NEEDS 守衛誤傷?)" >&2
    exit 1
fi
# 閘登錄表一致性(tools/verify-gates.tsv;docs/self-improve-plan-v2.md SDL2):登錄表在且未關閉
# (VERIFY_GATES=0 關)時,全量本輪計數必須等於登錄表列數 — 加 / 減 / 改閘卻沒重捕登錄表 = 漂移
# (AGENTS 寫 128、實跑 130 的教訓)。非計數閘(不進 pass / fail);選擇性建置模式只提示不判。
REG="$REPO_ROOT/tools/verify-gates.tsv"
if [ "${VERIFY_GATES:-1}" != "0" ] && [ -f "$REG" ]; then
    # 資料列數(不含表頭),只計本平台:platform = -(兩平台)或本平台名(adb 平台限定題的條件分支)
    reg_n=$(awk -F'\t' -v p="$(uname | sed 's/Darwin/darwin/; s/Linux/linux/')" 'NR>1 && $1 ~ /^[0-9]+$/ && ($6 == "-" || $6 == p)' "$REG" | wc -l | tr -d ' ')
    if [ "$skip" -eq 0 ] && [ "$pass" -ne "$reg_n" ]; then
        note_fail "閘數 $pass ≠ 登錄表 $reg_n 列(tools/verify-gates.tsv)— 改了閘就重捕:tools/verify-gates.sh capture"
        echo "FAIL: 閘數 $pass ≠ 登錄表 $reg_n 列(tools/verify-gates.tsv)— 改了閘就重捕:tools/verify-gates.sh capture" >&2
        exit 1
    elif [ "$skip" -ne 0 ]; then
        echo "INFO: 選擇性建置模式(pass $pass / skip $skip / 登錄表 $reg_n)— 登錄表一致性只在全量模式判定"
    fi
fi
exit 0

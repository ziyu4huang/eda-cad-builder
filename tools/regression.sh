#!/usr/bin/env bash
# tools/regression.sh — 各工具上游回歸測試 + baseline 摘要表
#
# 前置:tools/build.sh 已完成(output/stage + _builds/ 建置樹)。
# 輸出:stdout 摘要表 + docs/regression-baseline-<os>-<arch>.md(與 commit 一起構成對照基準)。
#
# suite 來源:
#   - yosys:suite 清單從 vendor/src/yosys/Makefile 的 test: 目標動態萃取,
#     逐 suite 在 _builds/yosys/yosys/tests/<suite> 跑 run-test.sh(跨 suite 平行)
#   - sby:make test(自動跳過缺依賴的測試)
#   - eqy:tests/plugin(run-test.sh)+ tests/python
#   - mcy:tests/mcy/(本 repo 自帶的最小突變範例,模擬式,免 solver)
#   - smtbmc:同一 formal 設計 × 5 引擎(yices/z3/boolector/bitwuzla/btor-btormc)
#   - solvers:SMT2 known-answer battery(sat/unsat × 4 solvers)
#   - ECP5/ICE40 端到端、icebox roundtrip、amaranth/migen → yosys、python 語法掃描
set -e
cd "$(dirname "$0")/.."
source builder/common.sh

REG_START=$(date +%s)   # 總耗時:速度基線的一部分(跨機對照需硬體脈絡)

export PATH="$STAGE_ROOT/bin:$PATH"
unset VERILATOR_ROOT
if [ -d "$STAGE_ROOT/share/tcl8.6" ]; then
    export TCL_LIBRARY="$STAGE_ROOT/share/tcl8.6"
fi
if [ "$(uname)" != "Darwin" ]; then
    export LD_LIBRARY_PATH="$STAGE_ROOT/lib:${LD_LIBRARY_PATH:-}"
fi

WORK="$BUILDS_ROOT/regression-work"
LOGS="$WORK/logs"
export BUILDS_ROOT REPO_ROOT STAGE_ROOT
rm -rf "$WORK"; mkdir -p "$LOGS"

SUMMARY="$WORK/summary.txt"
: > "$SUMMARY"

# --- SUITES=<glob,csv> 選擇性執行(P2)--------------------------------------
#   - 命中 SUITES 的 suite 照跑;其「前置鏈」自動帶入(記 PREREQ,不算被選)
#   - 未選 suite 記 NOTRUN(非 SKIP — baseline.sh 的 diff 把 PASS→SKIP 判翻壞)
#   - 過濾模式不寫 baseline doc(全量跑完才構成基準);baseline.sh local 強制全量
#   - SUITE_NEEDS 與 tools/plan-tests.sh 同源,兩處改一處要同步另一處
SUITE_PREREQ='
xls/gds|xls/synth-pnr
xls/synth-pnr|xls/hls
icebox/tools|e2e/ice40
e2e/orfs-ibex-drc|e2e/orfs-ibex
'

case_match() { # case_match <name> <glob,csv> → 0 = 命中任一 glob
    local n="$1" gs="$2" g
    local IFS=,
    for g in $gs; do
        case "$n" in $g) return 0 ;; esac
    done
    return 1
}

suite_selected() { # suite_selected <name> → echo run|prereq|notrun
    [ -n "${SUITES:-}" ] || { echo run; return 0; }
    case_match "$1" "$SUITES" && { echo run; return 0; }
    # SUITE_PREREQ 格式「suite|其前置」:LEFT=被選的 suite,RIGHT=要自動帶入的前置
    local line left right line2 left2 right2
    for line in $SUITE_PREREQ; do
        left=${line%%|*}; right=${line#*|}
        case_match "$left" "$SUITES" || continue
        case_match "$right" "$1" && { echo prereq; return 0; }
        for line2 in $SUITE_PREREQ; do      # 兩層鏈(xls/gds→synth-pnr→hls)
            left2=${line2%%|*}; right2=${line2#*|}
            [ "$left2" = "$right" ] || continue
            case_match "$right2" "$1" && { echo prereq; return 0; }
        done
    done
    echo notrun
}

suite() { # suite <name> <workdir> <cmd...>
    local name="$1" dir="$2"; shift 2
    local sel
    sel=$(suite_selected "$name")
    if [ "$sel" = notrun ]; then
        printf 'NOTRUN      %s\n' "$name" >> "$SUMMARY"
        progress NOTRUN 0 "$name"
        return 0
    fi
    local logname="${name//\//__}"   # log 檔名不可含 /
    local t0=$(date +%s)
    if ( cd "$dir" && "$@" ) > "$LOGS/$logname.log" 2>&1; then
        local st=PASS
    else
        local st=FAIL
    fi
    progress "$st" "$(( $(date +%s) - t0 ))" "$name"
    printf '%s %6ds %s\n' "$st" "$(( $(date +%s) - t0 ))" "$name" >> "$SUMMARY"
}

progress() { # progress <status> <secs> <suite> — 進度鏡射(iteration2-plan A3;L0101)
    # 主 log 在 regression 段原本 20–45 分鐘零輸出(結果只進 SUMMARY / logs),等待端分不清「長 suite」與「卡死」
    # (2026-12-27:相同參數輪詢 ~12 次、另開容器判活 4 次)。每個 suite 結束即一行到 stderr + 進度檔:
    # Linux 驅動的 stderr 直接進主 log;baseline local 讓 stderr 穿透(仍收進 regression.out)。
    # 一行 = 相鄰兩行間隔 < 最長 suite 時長 → eda_run_wait 的 idle 不再爆表。
    local line; line="$(date +%H:%M:%S) suite-progress: $1 ${2}s $3"
    printf '%s\n' "$line" >&2
    printf '%s\n' "$line" >> "$WORK/progress.log" 2>/dev/null || true
}

pool_run() { # pool_run <maxjobs> — 等 pool 有空位
    local max="$1"
    while [ "$(jobs -rp | wc -l | tr -d ' ')" -ge "$max" ]; do
        sleep 1
    done
}

echo "== 收集版本資訊 =="
VERSIONS="$WORK/versions.txt"
{
    yosys -V 2>/dev/null | head -1
    z3 -version 2>/dev/null | head -1
    yices-smt2 --version 2>/dev/null | head -1
    boolector --version 2>/dev/null | head -1
    bitwuzla --version 2>/dev/null | head -1
    nextpnr-ice40 --version 2>/dev/null | head -1
    nextpnr-ecp5 --version 2>/dev/null | head -1
    sby --version 2>/dev/null | head -1
    eqy --version 2>/dev/null | head -1
    python3 -V
} > "$VERSIONS" 2>/dev/null || true
cat "$VERSIONS"

echo "== 準備 mcy 突變範例 =="
MCY_PRJ="$WORK/mcy-counter"
mkdir -p "$MCY_PRJ"
cp tests/mcy/counter.v tests/mcy/counter_tb.v tests/mcy/test_sim.sh tests/mcy/config.mcy "$MCY_PRJ/"
chmod +x "$MCY_PRJ/test_sim.sh"

echo "== 準備 sby per-solver 設定 =="
for s in yices z3 boolector bitwuzla; do
    mkdir -p "$WORK/sby-$s"
    sed "s/SOLVER/$s/" tests/formal/counter_bmc.sby > "$WORK/sby-$s/counter_bmc.sby"
    cp tests/formal/counter_fv.v "$WORK/sby-$s/"
done
mkdir -p "$WORK/sby-btormc"
sed "s/smtbmc SOLVER/btor btormc/" tests/formal/counter_bmc.sby > "$WORK/sby-btormc/counter_bmc.sby"
cp tests/formal/counter_fv.v "$WORK/sby-btormc/"

echo "== 啟動回歸 suite(跨 suite 平行)=="
MAXJOBS=$(( NPROC > 8 ? 8 : NPROC ))
echo "平行度: $MAXJOBS"

# --- yosys 上游回歸(建置樹;序列執行 = 上游 make test 的語意,跨 suite 平行會踩共享暫存)---
# v0.71 起 tests 改「生成式 Makefile」:tests/Makefile 的 MK_TEST_DIRS 逐目錄
# generate_mk.py 產 Makefile,再逐目錄 make test(common.mk 的 YOSYS/ABC/SBY ?= 吃
# env override → 指向 stage)。排除:verific(專有庫)、vloghtb(需網路)、arch/* vendor
# 子目錄(只跑頂層 arch,與 0.44 時代一致)、abc_new(需上游新 ABC 整合與外部工具)、
# functional(上游預設關)、errors/lut/pyosys/smv/sva/tools/unit(上游自標 not-run 或
# CMake unit tests)
YOSYS_TREE="$BUILDS_ROOT/yosys/yosys"
if [ -d "$YOSYS_TREE/tests" ]; then
    suites=$(grep -oE '^MK_TEST_DIRS \+= \./[a-z_0-9/]+' "$YOSYS_TREE/tests/Makefile" | awk '{print $3}' | sed 's|^\./||' | sort -u \
        | grep -v -E '^(verific|vloghtb|arch/.+|abc_new.*|functional|errors|lut|pyosys|smv|sva|tools|unit)$')
    # ⚠️ summary 掃目錄下「所有」.result — 上輪殘留(slim 掉的測試、舊 run)會變幽靈
    #    判決;prep 前清空(common.mk clean 的最小化版)
    if ( cd "$YOSYS_TREE/tests" && find . -name '*.result' -delete && \
            YOSYS="$STAGE_ROOT/bin/yosys" ABC="$STAGE_ROOT/bin/yosys-abc" \
            SBY="$STAGE_ROOT/bin/sby" make prep >/dev/null 2>&1 ); then
        n_yosys=0
        for s in $suites; do
            d="$YOSYS_TREE/tests/$s"
            [ -d "$d" ] || continue
            if [ "$(suite_selected "yosys/$s")" = notrun ]; then
                printf 'NOTRUN      yosys/%s\n' "$s" >> "$SUMMARY"
                continue
            fi
            # 環境相依 suite:缺依賴 → 帶理由 SKIP(不是建置問題,是測試機工具)
            if [ "$s" = "arch" ] && ! bash -c 'declare -A a=([k]=v)' 2>/dev/null; then
                printf 'SKIP      yosys/%s(需 bash >= 4 的 associative array;macOS 系統 bash 為 3.2)\n' "$s" >> "$SUMMARY"
                continue
            fi
            if [ "$s" = "memories" ] && ! command -v gawk >/dev/null 2>&1; then
                printf 'SKIP      yosys/%s(需要 gawk;測試機未安裝)\n' "$s" >> "$SUMMARY"
                continue
            fi
            n_yosys=$((n_yosys+1))
            # 生成的 per-dir Makefile:`all` 跑測試(失敗不中斷,寫 .result)、
            # `summary` 給總判決(有 FAIL 時 exit 非 0)— 兩個一起下,順序執行
            suite "yosys/$s" "$d" env YOSYS="$STAGE_ROOT/bin/yosys" ABC="$STAGE_ROOT/bin/yosys-abc" \
                SBY="$STAGE_ROOT/bin/sby" make all summary
        done
        echo "yosys suites: $n_yosys"
    else
        printf 'SKIP      yosys/_all(tests 生成失敗 — make prep;見 %s/tests 下的生成 log)\n' "$YOSYS_TREE" >> "$SUMMARY"
    fi
else
    printf 'SKIP      yosys/_all(找不到 %s — 先跑 tools/build.sh)\n' "$YOSYS_TREE" >> "$SUMMARY"
fi

# --- formal:sby × 引擎 ---
for s in yices z3 boolector bitwuzla btormc; do
    suite "sby/bmc-$s" "$WORK/sby-$s" sby -f counter_bmc.sby &
    pool_run "$MAXJOBS"
done
# --- formal:sby prove ---
mkdir -p "$WORK/sby-prove"
cp tests/formal/counter_fv.v tests/formal/counter_prove.sby "$WORK/sby-prove/"
suite "sby/prove-yices" "$WORK/sby-prove" sby -f counter_prove.sby &
pool_run "$MAXJOBS"

# --- formal:SERV serv_alu bool 路徑組合性質(真 CPU ALU)yices ---
mkdir -p "$WORK/sby-serv-alu"
cp tests/serv/rtl/serv_alu.v tests/serv/formal/serv_alu_fv.v "$WORK/sby-serv-alu/"
sed "s/SOLVER/yices/" tests/serv/formal/serv_alu.sby > "$WORK/sby-serv-alu/serv_alu.sby"
suite "sby/serv_alu-yices" "$WORK/sby-serv-alu" sby -f serv_alu.sby &
pool_run "$MAXJOBS"

# --- SMT2 known-answer battery × solvers ---
for solver in z3 yices-smt2 boolector bitwuzla; do
    case "$solver" in
        yices-smt2) label="yices" ;;
        *)          label="$solver" ;;
    esac
    (
        if [ "$(suite_selected "solver/$label")" = notrun ]; then
            printf 'NOTRUN      solver/%s\n' "$label" >> "$SUMMARY"
            exit 0
        fi
        sat_out=$(("$solver" tests/formal/battery/bv_sat.smt2 2>/dev/null || true) | head -1)
        unsat_out=$(("$solver" tests/formal/battery/bv_unsat.smt2 2>/dev/null || true) | head -1)
        if [ "$sat_out" = "sat" ] && [ "$unsat_out" = "unsat" ]; then
            printf 'PASS      solver/%s(smt2 sat+unsat battery)\n' "$label" >> "$SUMMARY"
        else
            printf 'FAIL      solver/%s(sat=%s unsat=%s)\n' "$label" "$sat_out" "$unsat_out" >> "$SUMMARY"
        fi
    ) &
    pool_run "$MAXJOBS"
done

# --- sby 上游 tests(自動跳過缺依賴)---
SBY_TREE="$BUILDS_ROOT/sby/sby"
if [ -d "$SBY_TREE/tests" ]; then
    suite "sby/upstream-tests" "$SBY_TREE" make test &
    pool_run "$MAXJOBS"
fi
# --- eqy 上游 tests ---
EQY_TREE="$BUILDS_ROOT/eqy/eqy"
if [ -d "$EQY_TREE/tests/plugin" ]; then
    suite "eqy/plugin-tests" "$EQY_TREE/tests/plugin" bash run-test.sh &
    pool_run "$MAXJOBS"
fi
# --- mcy 突變回歸 ---
suite "mcy/counter-sim" "$MCY_PRJ" bash -c "mcy init -f && mcy run && mcy list COVERED > covered.txt" &
pool_run "$MAXJOBS"

wait

# --- 端到端與工具鏈 suite(序列,快)---
suite "e2e/ice40" "$REPO_ROOT" bash -c '
    yosys -p "read_verilog tests/blinky.v; synth_ice40 -top blinky -json $BUILDS_ROOT/regression-work/i.json" >/dev/null 2>&1 &&
    nextpnr-ice40 --up5k --package sg48 --json $BUILDS_ROOT/regression-work/i.json --pcf tests/blinky.pcf --asc $BUILDS_ROOT/regression-work/i.asc --freq 12 >/dev/null 2>&1 &&
    icepack $BUILDS_ROOT/regression-work/i.asc $BUILDS_ROOT/regression-work/i.bin >/dev/null 2>&1 &&
    [ -s $BUILDS_ROOT/regression-work/i.bin ]'

suite "e2e/ecp5" "$REPO_ROOT" bash -c '
    yosys -p "read_verilog tests/ecp5/counter.v; synth_ecp5 -top counter -json $BUILDS_ROOT/regression-work/e.json" >/dev/null 2>&1 &&
    nextpnr-ecp5 --25k --package CABGA381 --json $BUILDS_ROOT/regression-work/e.json --textcfg $BUILDS_ROOT/regression-work/e.config --lpf-allow-unconstrained >/dev/null 2>&1 &&
    ecppack --input $BUILDS_ROOT/regression-work/e.config --bit $BUILDS_ROOT/regression-work/e.bit >/dev/null 2>&1 &&
    [ -s $BUILDS_ROOT/regression-work/e.bit ]'

# --- SERV 真設計基線(RV32E CPU)端到端 ---
suite "e2e/serv-ecp5" "$REPO_ROOT" bash -c '
    yosys -p "read_verilog tests/serv/rtl/*.v tests/serv/serv_pnr_top.v; synth_ecp5 -top serv_pnr_top -json $BUILDS_ROOT/regression-work/s.json" >/dev/null 2>&1 &&
    nextpnr-ecp5 --85k --package CABGA756 --json $BUILDS_ROOT/regression-work/s.json --textcfg $BUILDS_ROOT/regression-work/s.config --lpf-allow-unconstrained >/dev/null 2>&1 &&
    ecppack --input $BUILDS_ROOT/regression-work/s.config --bit $BUILDS_ROOT/regression-work/s.bit >/dev/null 2>&1 &&
    [ -s $BUILDS_ROOT/regression-work/s.bit ]'

suite "e2e/serv-pnr" "$REPO_ROOT" bash -c '
    W=$BUILDS_ROOT/regression-work
    yosys -p "read_verilog tests/serv/rtl/*.v tests/serv/serv_pnr_top.v; synth -top serv_pnr_top -flatten; dfflibmap -liberty tests/pnr/asap7_pnr_seq_ss.lib; abc -liberty tests/pnr/asap7_pnr_cells_ss.lib; hilomap -singleton -hicell TIEHIx1_ASAP7_75t_R H -locell TIELOx1_ASAP7_75t_R L; clean; write_verilog -noattr $W/serv_pnr_netlist.v" >/dev/null 2>&1 &&
    env REPO_ROOT=$REPO_ROOT WORK_DIR=$W openroad -no_splash -no_init -exit tests/serv/pnr_serv_flow.tcl > $W/serv_pnr_flow.log 2>&1 &&
    [ -f $W/serv_drc.rpt ] && [ ! -s $W/serv_drc.rpt ]'

# --- Ibex 真設計基線(RV32IMC)× ORFS sky130hd platform(A6)---
# 第二個「RTL → GDS」真設計基線:ORFS 流程(read_slang 綜合 → P&R → GDS)+
# Magic DRC 零違規。工作樹 = WORK_HOME 隔離;design 由 builder/orfs.sh materialize
# 進 stage(vendored Ibex v2.1.0 + tests/orfs/ibex 設定,見 builder/orfs.sh 檔頭)。
suite "e2e/orfs-ibex" "$REPO_ROOT" bash -c '
    OW=$BUILDS_ROOT/regression-work/orfs-ibex; mkdir -p $OW
    export YOSYS_EXE=$STAGE_ROOT/bin/yosys OPENROAD_EXE=$STAGE_ROOT/bin/openroad
    export OPENSTA_EXE=$STAGE_ROOT/bin/sta
    export KLAYOUT_CMD=$STAGE_ROOT/bin/klayout KLAYOUT_EXE=$STAGE_ROOT/bin/klayout
    export PDK_ROOT=$STAGE_ROOT/share/pdk
    ( cd $STAGE_ROOT/share/orfs/flow && \
      WORK_HOME=$OW make DESIGN_CONFIG=designs/sky130hd/ibex/config.mk all gds ) \
      > $OW/flow.log 2>&1 &&
    [ -s $OW/results/sky130hd/ibex/base/6_final.gds ]'

suite "e2e/orfs-ibex-drc" "$REPO_ROOT" bash -c '
    OW=$BUILDS_ROOT/regression-work/orfs-ibex
    GDS=$OW/results/sky130hd/ibex/base/6_final.gds
    TECH=$STAGE_ROOT/share/pdk/sky130/sky130A/libs.tech/magic/sky130A.tech
    ( cd $OW && GDS_FILE=$GDS PDK_TECH=$TECH TOP=ibex_core \
      $STAGE_ROOT/bin/magic -T $TECH -dnull -noconsole \
      < $REPO_ROOT/tests/orfs/signoff_drc.tcl ) > $OW/drc.log 2>&1 &&
    grep -q "^DRC-VIOLATIONS: 0$" $OW/drc.log'

# --- I2C master IP(Phase 9):RTL → GDS + 簽核,手寫 RTL(sv)與 XLS/DSLX(xls)兩個前端 ---
# tests/i2c/run_gds.sh = ORFS sky130hd make all gds(WORK_HOME 隔離)→ KLayout 讀回 → Magic DRC
# → netgen LVS → WNS;design 由 builder/orfs.sh materialize 進 stage(tests/orfs/i2c-{sv,xls});
# sv 簽核後接 run_gds_negctl.sh(7 個判準對壞產物必紅:破壞網表 / 負 WNS / 無數值 WNS /
# 有計數 DRC / 無 DRC 行 / 無 GDS / 壞 config);
# xls kernel 為執行期產物(xls/gen.sh → I2C_XLS_DIR)。每個 3–5 min。
suite "e2e/i2c-sv-gds" "$REPO_ROOT" bash -c '
    W=$BUILDS_ROOT/regression-work/i2c-sv
    tests/i2c/run_gds.sh sv $W && tests/i2c/run_gds_negctl.sh $W/orfs-work $W/negctl'
suite "e2e/i2c-xls-gds" "$REPO_ROOT" bash -c '
    tests/i2c/run_gds.sh xls $BUILDS_ROOT/regression-work/i2c-xls'

# --- XLS HLS 前端(Phase 5):DSLX spec → GDS 全鏈 ---
# 序列相依(spec→IR→Verilog→synth→P&R→GDS),動線同 tools/xls2gds.sh;
# 逐步切 suite,失敗點精確。綜合/P&R 參數語意見 verify.sh XLS 段與 pitfalls.md。
suite "xls/hls" "$REPO_ROOT" bash -c '
    XW=$BUILDS_ROOT/regression-work/xls; mkdir -p $XW
    ir_converter_main --dslx_stdlib_path="$STAGE_ROOT/share/xls/dslx/stdlib" \
        --top=mac16 tests/xls/spec/mac.x > $XW/mac16.ir &&
    opt_main $XW/mac16.ir > $XW/mac16.opt.ir &&
    codegen_main --generator=combinational --module_name=mac16 \
        --output_verilog_path=$XW/mac16.v $XW/mac16.opt.ir >/dev/null 2>&1 &&
    grep -q "module mac16" $XW/mac16.v &&
    iverilog -g2012 -o $XW/mac16.sim $XW/mac16.v tests/xls/mac_tb.v &&
    vvp $XW/mac16.sim > $XW/mac16_tb.log 2>&1 &&
    grep -q MAC16_TB_ALL_PASS $XW/mac16_tb.log'

suite "xls/synth-pnr" "$REPO_ROOT" bash -c '
    XW=$BUILDS_ROOT/regression-work/xls
    yosys -p "read_verilog -sv $XW/mac16.v; synth -top mac16 -flatten; opt_clean -purge; rename -enumerate; dfflibmap -liberty tests/pnr/asap7_pnr_seq_ss.lib; abc -liberty tests/pnr/asap7_pnr_cells_ss.lib; hilomap -singleton -hicell TIEHIx1_ASAP7_75t_R H -locell TIELOx1_ASAP7_75t_R L; clean; write_verilog -noattr $XW/mac16_synth.v" >/dev/null 2>&1 &&
    [ -s $XW/mac16_synth.v ] &&
    env WORK_DIR=$XW REPO_ROOT=$REPO_ROOT NETLIST=$XW/mac16_synth.v TOP=mac16 \
        DRC_RPT=$XW/mac16_drc.rpt DEF_OUT=$XW/mac16_out.def \
        openroad -no_init -exit tests/xls/pnr_comb_flow.tcl > $XW/pnr.log 2>&1 &&
    [ -s $XW/mac16_out.def ] && [ ! -s $XW/mac16_drc.rpt ]'

suite "xls/gds" "$REPO_ROOT" bash -c '
    XW=$BUILDS_ROOT/regression-work/xls
    python3 $REPO_ROOT/tools/def2gds.py --cell-name=mac16 \
        tests/pnr/asap7_tech_1x_201209.lef $XW/mac16_out.def $XW/mac16.gds \
        > $XW/gds.log 2>&1 &&
    [ -s $XW/mac16.gds ] &&
    [ "$(head -c 4 $XW/mac16.gds | od -An -tx1 | tr -d " \n")" = 00060002 ] &&
    [ "$(tail -c 4 $XW/mac16.gds | od -An -tx1 | tr -d " \n")" = 00040400 ]'

suite "icebox/tools" "$REPO_ROOT" bash -c '
    W=$BUILDS_ROOT/regression-work
    yosys -p "read_verilog tests/counter.v; synth_ice40 -top counter -json $W/c1k.json" >/dev/null 2>&1 &&
    nextpnr-ice40 --hx1k --package tq144 --json $W/c1k.json --asc $W/c1k.asc >/dev/null 2>&1 &&
    icebox_stat $W/c1k.asc >/dev/null &&
    icebox_explain $W/c1k.asc >/dev/null &&
    icebox_vlog $W/c1k.asc > $W/c1k.v && grep -q module $W/c1k.v &&
    iceunpack $W/i.bin > $W/i_rt.asc && [ -s $W/i_rt.asc ]'

suite "pyhdl/amaranth" "$REPO_ROOT" bash -c '
    python3 tests/pyhdl/amaranth_counter.py $BUILDS_ROOT/regression-work/a.il >/dev/null 2>&1 &&
    yosys -p "read_rtlil $BUILDS_ROOT/regression-work/a.il; check -assert" >/dev/null 2>&1'

suite "pyhdl/migen" "$REPO_ROOT" bash -c '
    python3 tests/pyhdl/migen_counter.py $BUILDS_ROOT/regression-work/m.v >/dev/null 2>&1 &&
    yosys -p "read_verilog $BUILDS_ROOT/regression-work/m.v; check -assert" >/dev/null 2>&1'

suite "python/compileall" "$REPO_ROOT" bash -c '
    python3 -m compileall -q output/stage/lib/python3.12/site-packages 2>/dev/null && \
    python3 -c "import amaranth, migen, vcd, jinja2, markupsafe, jschon, rfc3986, click"'

# ============================================================
echo
echo "== regression 摘要 =="
pass=$(grep -c '^PASS' "$SUMMARY" || true)
fail=$(grep -c '^FAIL' "$SUMMARY" || true)
skip=$(grep -c '^SKIP' "$SUMMARY" || true)
notrun=$(grep -c '^NOTRUN' "$SUMMARY" || true)
sort -k3 "$SUMMARY" | tee "$WORK/summary-sorted.txt"
echo "-----------------------------------------"
echo "總計: $pass PASS, $fail FAIL, $skip SKIP${notrun:+, $notrun NOTRUN}"

# baseline 文件(過濾模式不寫 — 全量跑完才構成對照基準)
BASELINE="docs/regression-baseline-$ARCH.md"
REG_ELAPSED=$(( $(date +%s) - REG_START ))
# CPU 型號:darwin=sysctl;x86 Linux=/proc/cpuinfo;ARM Linux=/proc/cpuinfo 無 model name → lscpu
# (VM 內可能三者皆空/為 "-",此時以 host 平台的 baseline 為準)
CPU_MODEL=$( (sysctl -n machdep.cpu.brand_string 2>/dev/null \
    || grep -m1 "model name" /proc/cpuinfo 2>/dev/null | cut -d: -f2 \
    || lscpu 2>/dev/null | grep -m1 "Model name" | cut -d: -f2 \
    || echo "n/a") | sed 's/^ *//')
# 容器/VM 內三個探測來源可能全空 → 由 host 端(test-linux-docker.sh / baseline.sh)帶入
CPU_MODEL="${REGRESSION_HARDWARE:-$CPU_MODEL}"
if [ -z "${SUITES:-}" ]; then
{
    echo "# Regression Baseline"
    echo
    echo "- 日期: $(date +%Y-%m-%d)"
    # 容器樹無 .git(git archive 同步)→ host 端帶 REGRESSION_GIT_SHA 記名
    echo "- git: $(git rev-parse --short HEAD 2>/dev/null || echo "${REGRESSION_GIT_SHA:-n/a}")"
    echo "- 平台: $ARCH"
    echo "- 硬體: ${CPU_MODEL:-n/a} × $( (sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo '?') ) cores"
    echo "- 平行度: $MAXJOBS"
    echo "- 總耗時: ${REG_ELAPSED}s(速度基線;times 隨硬體/負載浮動,FAIL/PASS 才是判準)"
    echo
    echo "## 版本"
    echo '```'
    cat "$VERSIONS"
    echo '```'
    echo
    echo "## 結果: $pass PASS, $fail FAIL, $skip SKIP"
    echo
    echo '```'
    sort -k3 "$SUMMARY"
    echo '```'
    echo
    echo "## 說明"
    echo
    echo "- \`yosys/*\`:yosys v0.71 上游回歸(suite 清單取自 tests/Makefile 的 MK_TEST_DIRS;"
    echo "  v0.71 起為生成式 Makefile — 先 make prep 逐目錄 generate_mk.py,再逐 suite make test;"
    echo "  YOSYS/ABC/SBY 以 env 指向 stage;序列執行 = 上游 make test 語意;排除 verific(專有庫)、"
    echo "  vloghtb(需網路)、arch/* vendor 子目錄、abc_new(需外部工具)、上游自標 not-run 的 dirs;"
    echo "  arch 需 bash>=4、memories 需 gawk — 測試機缺依賴時記 SKIP)"
    echo "- \`sby/*\`:SymbiYosys BMC(prove/induction)與 per-solver 引擎;upstream-tests 為 sby 自帶測試(缺依賴自動跳過;v0.71 起 slim 掉硬性依賴 GNU timeout 的 regression/jobserver_timeout — 見 vendor.sh)"
    echo "- \`sby/serv_alu-yices\`:SERV 真設計基線 — serv_alu bool 路徑組合性質(xor/or/and/zero)"
    echo "- \`sby/bmc-btormc\`:sby 的 btor 引擎(boolector btormc)"
    echo "- \`solver/*\`:SMT2 known-answer battery(sat + unsat)"
    echo "- \`eqy/*\`:EQY plugin 測試(yosys plugin 機制)"
    echo "- \`mcy/*\`:MCY 突變覆蓋(模擬式 testbench,本 repo 最小範例)"
    echo "- \`e2e/*\`:ICE40 與 ECP5 端到端(synth → PnR → bitstream);serv-* 為 SERV RV32E 真設計(ECP5 位元流 + asap7 P&R DRT 零 violation);"
    echo "  orfs-ibex 為 Ibex RV32IMC 真設計 × ORFS sky130hd(read_slang 綜合 → P&R → GDS;"
    echo "  -drc = Magic sky130A DRC 零違規)— 第二個 RTL→GDS 真設計基線,詳 tests/orfs/README.md;"
    echo "  i2c-sv-gds / i2c-xls-gds = I2C master IP 兩個前端(手寫 RTL / XLS-DSLX kernel)× ORFS sky130hd"
    echo "  → GDS → Magic DRC 零違規 → netgen LVS match → WNS ≥ 0(tests/i2c/run_gds.sh;契約 tests/i2c/README.md)"
    echo "- \`xls/*\`:XLS HLS 前端(Phase 5)spec → GDS 全鏈:DSLX → IR → opt → combinational"
    echo "  Verilog → iverilog self-checking TB → asap7 綜合 → OpenROAD P&R(零 DRC)→ GDSII;"
    echo "  序列相依,動線同 tools/xls2gds.sh"
    echo "- \`icebox/*\`:icebox_stat/explain/vlog + icepack↔iceunpack roundtrip(asc↔hlc 有 icestorm main 上游缺陷,見 MVP)"
    echo "- \`pyhdl/*\`:amaranth / migen elaboration → yosys"
    echo "- \`python/*\`:site-packages 全量語法掃描(compileall)+ import"
    echo
    echo "詳細 log:_builds/regression-work/logs/<suite>.log"
} > "$BASELINE"
echo "baseline 文件:$BASELINE"
else
    echo "SUITES 過濾模式(SUITES=$SUITES)— 不寫 baseline doc(全量模式才構成基準)"
fi

[ "$fail" -eq 0 ]

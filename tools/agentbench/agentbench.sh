#!/usr/bin/env bash
# agentbench.sh — agent 評測 harness 入口(E1/AB1 骨架)。
# 用法:
#   tools/agentbench/agentbench.sh verify <taskpack> <solution> --agent <name>
#   tools/agentbench/agentbench.sh run   <taskpack> --cmd '...' --agent <name> [--rounds N]
#   tools/agentbench/agentbench.sh feedback <taskpack> <verify run dir> [--out F]
#                                        (agent-in-loop 回饋包;level=outcome)
#   tools/agentbench/agentbench.sh report
#   tools/agentbench/agentbench.sh sweep --roots DIR... --cmd '...' --agent <name>
#                                        (所有 taskpack 逐題 run = 基線掃描)
#   tools/agentbench/agentbench.sh diff <results 舊> <results 新>
#                                        (SL4 A/B 逐題 diff;rc 1 = 有 PASS→FAIL)
#   tools/agentbench/agentbench.sh check      (AB5:私有題識別字 × .agents/skills)
#   tools/agentbench/agentbench.sh selfcheck <taskpack> <solution> [--kind K]... [--tb F]...
#                                        (agent 端自檢 / tool loop;不碰隱藏 TB;見 ab.py)
#   tools/agentbench/agentbench.sh selftest   (demo taskpack:good→PASS / bad→FAIL)
# 核心邏輯在 ab.py;這層只負責環境(stage 工具上 PATH)與 selftest 編排。
# 離線契約(鐵則 1):run/verify/feedback/selfcheck/report/sweep/diff/check/selftest 一律不觸網。
set -e
cd "$(dirname "$0")/../.."
source builder/common.sh
export PATH="$STAGE_ROOT/bin:$PATH"
AB="$REPO_ROOT/tools/agentbench"

case "${1:-}" in
    verify) shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$@" ;;
    run)    shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" run "$@" ;;
    feedback) shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" feedback "$@" ;;
    report) shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" report "$@" ;;
    sweep)  shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" sweep "$@" ;;
    diff)   shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" diff "$@" ;;
    check)  shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" check "$@" ;;
    selfcheck) shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" selfcheck "$@" ;;
    selftest)
        W="$BUILDS_ROOT/agentbench-selftest"; rm -rf "$W"; mkdir -p "$W"
        TP="$AB/taskpack/demo/sum1to5"
        # (1) good 解 → verify 必須 PASS(rc 0)
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$TP" "$TP/selftest/good.v" \
            --agent selftest --results "$W" > "$W/good.log" 2>&1 || {
            cat "$W/good.log"; die "agentbench selftest:good 解應 PASS"; }
        # (2) bad 解 → verify 必須 FAIL(rc 非 0)
        if "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$TP" "$TP/selftest/bad.v" \
            --agent selftest --results "$W" > "$W/bad.log" 2>&1; then
            cat "$W/bad.log"; die "agentbench selftest:bad 解應 FAIL"
        fi
        # (3) run 子命令:亂寫的 --cmd 不產 solution → validity FAIL 收案
        if "$STAGE_ROOT/bin/python3" "$AB/ab.py" run "$TP" --cmd 'true' \
            --agent selftest --results "$W" > "$W/run.log" 2>&1; then
            cat "$W/run.log"; die "agentbench selftest:無產物的 run 應 FAIL"
        fi
        # (4) report 彙總(含 3 筆結果,2 FAIL 1 PASS;依題視圖 = 同題取最新 → run 的 validity FAIL)
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" report --results "$W" > "$W/report.md"
        grep -q "^3 run:1 PASS / 2 FAIL" "$W/report.md" || {
            cat "$W/report.md"; die "agentbench selftest:report 計數不符"; }
        grep -qF "1 題:0 PASS / 1 FAIL|class:validity:1" "$W/report.md" || {
            cat "$W/report.md"; die "agentbench selftest:report 依題視圖應為 1 題 FAIL(validity)"; }
        # (5) check 污染檢查(AB5;2026-12-23 起分「內容詞 / 結構詞」):
        #     乾淨目標 → PASS(識別字集非空 — 用預設 roots = 全部 pack,與 verify 閘同口徑;demo / cvdp 單獨只有
        #     結構詞或公開面可見的 DUT 名,預設模式會判「掃描面破損」,這是對的);
        #     植入「內容詞」(hidden 檔內 module 名 ≠ 檔名 stem)→ 必 FAIL 並點名;
        #     植入「結構詞」(hidden 檔名 stem)→ 預設 PASS(F21 / L0021 的結構性誤報家族不再擋)、--strict 必 FAIL。
        #     合成 pack,不依賴真題內容。
        mkdir -p "$W/clean-target"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" check \
            --targets "$W/clean-target" > "$W/check1.log" 2>&1 || {
            cat "$W/check1.log"; die "agentbench selftest:check 乾淨目標應 PASS"; }
        grep -q "識別字 × " "$W/check1.log" || {
            cat "$W/check1.log"; die "agentbench selftest:check 應抽出非空識別字集"; }
        FP="$W/fake-pack"; mkdir -p "$FP/private" "$FP/public" "$W/fake-skills"
        printf 'task: fake\nhidden:\n  - private/tb_probe_fixture.v\n' > "$FP/task.yaml"
        printf 'module tb_probe_fixture; endmodule\nmodule secret_probe_dut; endmodule\n' > "$FP/private/tb_probe_fixture.v"
        printf 'spec\n' > "$FP/public/spec.md"
        printf '參考 secret_probe_dut 的做法\n' > "$W/fake-skills/leaked.md"
        if "$STAGE_ROOT/bin/python3" "$AB/ab.py" check --roots "$FP" \
            --targets "$W/fake-skills" > "$W/check2.log" 2>&1; then
            cat "$W/check2.log"; die "agentbench selftest:check 植入內容詞應 FAIL"
        fi
        grep -q "POLLUTE secret_probe_dut" "$W/check2.log" || {
            cat "$W/check2.log"; die "agentbench selftest:check 應點名被植入的內容詞"; }
        printf '參考 tb_probe_fixture 的做法\n' > "$W/fake-skills/leaked.md"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" check --roots "$FP" \
            --targets "$W/fake-skills" > "$W/check3.log" 2>&1 || {
            cat "$W/check3.log"; die "agentbench selftest:check 結構詞(檔名 stem)預設不應誤報"; }
        if "$STAGE_ROOT/bin/python3" "$AB/ab.py" check --strict --roots "$FP" \
            --targets "$W/fake-skills" > "$W/check4.log" 2>&1; then
            cat "$W/check4.log"; die "agentbench selftest:check --strict 應連結構詞一起收(舊行為)"
        fi
        grep -q "POLLUTE tb_probe_fixture" "$W/check4.log" || {
            cat "$W/check4.log"; die "agentbench selftest:check --strict 應點名結構詞"; }
        # (5b) --strict-no-public(交付稽核口徑;2026-12-23 SDL5 L0071):strict 全收,但「該 pack 公開面看得到的詞」不算私有。
        #     正控:結構詞 tb_probe_fixture 同時寫進 public/spec.md → --strict-no-public PASS(目標裡仍是它);
        #     負控:換成內容詞 secret_probe_dut → --strict-no-public 必 FAIL 並點名(公開面排除只救公開詞);之後還原 spec.md。
        printf 'spec\nthe top is tb_probe_fixture\n' > "$FP/public/spec.md"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" check --strict-no-public --roots "$FP" \
            --targets "$W/fake-skills" > "$W/check5.log" 2>&1 || {
            cat "$W/check5.log"; die "agentbench selftest:check --strict-no-public 對公開面可見的結構詞應 PASS"; }
        grep -q "PASS(strict-no-public)" "$W/check5.log" || {
            cat "$W/check5.log"; die "agentbench selftest:check --strict-no-public PASS 行應標明口徑"; }
        printf '參考 secret_probe_dut 的做法\n' > "$W/fake-skills/leaked.md"
        if "$STAGE_ROOT/bin/python3" "$AB/ab.py" check --strict-no-public --roots "$FP" \
            --targets "$W/fake-skills" > "$W/check6.log" 2>&1; then
            cat "$W/check6.log"; die "agentbench selftest:check --strict-no-public 對內容詞應 FAIL"
        fi
        grep -q "POLLUTE secret_probe_dut" "$W/check6.log" || {
            cat "$W/check6.log"; die "agentbench selftest:check --strict-no-public 應點名內容詞"; }
        printf 'spec\n' > "$FP/public/spec.md"
        # (6) feedback 回饋包的洩漏邊界(合成 log 放 fake rundir,不依賴真題結果):
        #     兩級都必有 — lint 警告行、交付檔編譯診斷、driver 判定行、tb-print 判定詞次數;
        #     兩級都必無 — TB 原始碼 / traceback / + where / INFO 級 TB 日誌 / 私有識別字;
        #     assert 級獨有 — TB 失敗訊息(警示級日誌 + assertion 訊息),outcome 級不得出現
        FR="$W/fb-rundir"; mkdir -p "$FR"
        cat > "$FR/result.json" <<'EOF'
{"task": "cocotb2-demo", "bench": "demo", "agent": "selftest", "overall": "FAIL",
 "class": "tb-fail", "validity": [{"glob": "solution/*.sv", "verdict": "PASS"}],
 "metrics": [
  {"name": "cocotb2", "verdict": "FAIL", "class": "tb-fail", "error": null},
  {"name": "cid007-lint", "verdict": "FAIL", "class": "tb-fail", "error": null},
  {"name": "sim-iverilog", "verdict": "FAIL", "class": "tb-fail", "error": null}],
 "budget": {"seconds_limit": 120, "wall": 1.5}, "solution": ["demo_counter.sv"]}
EOF
        cat > "$FR/log-cocotb2.txt" <<EOF
     0.00ns INFO     cocotb                             Running tests
     0.00ns INFO     cocotb.regression                  running test_demo_counter.test_alpha (1/2)
                            TB docstring must not leak
    10.00ns INFO     cocotb.demo_counter                 Input: 7 Output: SECRET_EXP
    20.00ns WARNING  test_demo_counter.test_alpha       mismatch expected=DEADBEEF got=0000
                                                        assert dut.out.value == SECRET_EXP
                                                        Traceback (most recent call last):
                                                          File "/x/private/tb/test_demo_counter.py", line 45, in test_alpha
                                                            assert dut.o.value == exp, "mismatch"
                                                        AssertionError: got=DEADBEEF want=CAFEBABE
                                                        assert 36893488147419103232 == 40630856516737433600
                                                         +  where Logic('x') = LogicObject(demo_counter.o).value
    20.00ns WARNING  cocotb.regression                  test_demo_counter.test_alpha failed
    20.00ns INFO     cocotb.regression                  test_demo_counter.test_beta passed
                                                        ** test_demo_counter.test_alpha   FAIL   10.00   0.00   1.0  **
                                                        ** test_demo_counter.test_beta    PASS   10.00   0.00   1.0  **
                                                        ** TESTS=2 PASS=1 FAIL=1 SKIP=0   10.00   0.00   2.0  **
FAIL tests=2 failures=1 errors=0
$FR/solution/demo_counter.sv:7: syntax error
EOF
        # 失敗情境(SL5-b ③):log 以 AB-TRACE-BEGIN/END 分段 → 失敗測例對到該跑的 VCD
        # (頂層訊號變化;標記行本身與 rundir 路徑不得進回饋)
        mkdir -p "$FR/trace-cocotb2"
        "$STAGE_ROOT/bin/python3" - "$FR" <<'EOF'
import sys
p = sys.argv[1]
log = open(p + "/log-cocotb2.txt").read().splitlines()
out, done = [], False
for ln in log:
    if "test_alpha failed" in ln and not done:
        out.append("AB-TRACE-BEGIN %s/trace-cocotb2/trace-results.xml.vcd" % p)
        out.append(ln)
        out.append("AB-TRACE-END %s/trace-cocotb2/trace-results.xml.vcd" % p)
        done = True
    else:
        out.append(ln)
open(p + "/log-cocotb2.txt", "w").write("\n".join(out) + "\n")
open(p + "/trace-cocotb2/trace-results.xml.vcd", "w").write("""$date
	Sat Dec 19 16:00:00 2026
$end
$timescale
	1ns
$end
$scope module demo_counter $end
$var wire 1 ! clk $end
$var wire 8 " a [7:0] $end
$var wire 8 # out [7:0] $end
$upscope $end
$enddefinitions $end
#0
$dumpvars
0!
b00000000 "
b00000000 #
$end
#10
1!
b00001010 "
#20
b00001111 #
1!
""")
EOF
        cat > "$FR/log-cid007-lint.txt" <<'EOF'
FAIL: cid007-lint verilator rc=1 errors=1 warnings=2
  | %Warning-UNUSEDSIGNAL: demo_counter.sv:44:25: Bits of signal are not used: 'temp_y'[31:16]
  | %Warning-DECLFILENAME: private/tb/test_demo_counter:3:1: Declared module name matches file
  | %Error: Exiting due to 2 warning(s)
EOF
        cat > "$FR/log-sim-iverilog.txt" <<'EOF'
FAIL tb_sum5: y=14 expect=15 at n=5
PASS tb_sum5 partial
EOF
        # taskpack 用 cocotb2-demo:hidden = private/tb/test_demo_counter.py → 私有識別字
        FBD="$AB/taskpack/demo/cocotb2-demo"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" feedback "$FBD" "$FR" > "$W/fb-assert.md" 2>&1 || {
            cat "$W/fb-assert.md"; die "agentbench selftest:feedback(assert)應產生成力"; }
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" feedback "$FBD" "$FR" --level outcome \
            > "$W/fb-outcome.md" 2>&1 || {
            cat "$W/fb-outcome.md"; die "agentbench selftest:feedback(outcome)應產生成力"; }
        for pat in '%Warning-UNUSEDSIGNAL: demo_counter.sv:44:25' \
                   'solution/demo_counter.sv:7: syntax error' 'FAIL tests=2 failures=1 errors=0' \
                   'test_alpha failed'; do
            for lvl in assert outcome; do
                grep -qF -- "$pat" "$W/fb-$lvl.md" || {
                    cat "$W/fb-$lvl.md"
                    die "agentbench selftest:feedback($lvl)應含「${pat}」"; }
            done
        done
        grep -qF 'FAIL ×1' "$W/fb-outcome.md" || {
            cat "$W/fb-outcome.md"; die "agentbench selftest:feedback(outcome)應含 tb-print 判定詞次數"; }
        for pat in 'Traceback' 'private/tb' '+  where' 'SECRET_EXP' 'docstring' \
                   'test_demo_counter' 'DECLFILENAME'; do
            for lvl in assert outcome; do
                if grep -qF -- "$pat" "$W/fb-$lvl.md"; then
                    cat "$W/fb-$lvl.md"; die "agentbench selftest:feedback($lvl)洩漏「$pat」"
                fi
            done
        done
        grep -qF 'DEADBEEF' "$W/fb-outcome.md" && {
            cat "$W/fb-outcome.md"; die "agentbench selftest:outcome 級不得含 TB 失敗訊息"; }
        # assert 級獨有:TB 失敗訊息(cocotb 警示級日誌 + assertion 訊息 + tb-print FAIL 行)
        for pat in '[WARNING] mismatch expected=DEADBEEF got=0000' \
                   'AssertionError: got=DEADBEEF want=CAFEBABE' \
                   'FAIL tb_sum5: y=14 expect=15 at n=5' \
                   '### test_alpha @20.00ns' '@0.00ns  clk=0 a=0x00 out=0x00' \
                   '@20.00ns  clk=1 out=0x0f'; do
            grep -qF -- "$pat" "$W/fb-assert.md" || {
                cat "$W/fb-assert.md"; die "agentbench selftest:feedback(assert)應含「${pat}」"; }
            grep -qF -- "$pat" "$W/fb-outcome.md" && {
                cat "$W/fb-outcome.md"; die "agentbench selftest:feedback(outcome)不得含「${pat}」"; }
        done
        grep -qF '失敗情境' "$W/fb-outcome.md" && { cat "$W/fb-outcome.md"; die "agentbench selftest:outcome 級不得帶失敗情境"; }
        for pat in 'AB-TRACE' 'trace-cocotb2'; do
            for lvl in assert outcome; do
                if grep -qF -- "$pat" "$W/fb-$lvl.md"; then
                    cat "$W/fb-$lvl.md"; die "agentbench selftest:feedback($lvl)不得出現「${pat}」(標記行 / rundir 路徑不回)"
                fi
            done
        done
        # 真 verifier 管線:cocotb2 的 FAIL 落 VCD、feedback 帶失敗情境;PASS 不帶;--no-trace 不落檔
        TPC="$AB/taskpack/demo/cocotb2-demo"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$TPC" "$TPC/selftest/bad.sv" \
            --agent selftest --results "$W/c2" > "$W/c2-bad.log" 2>&1 && {
            cat "$W/c2-bad.log"; die "agentbench selftest:cocotb2-demo bad 解應 FAIL"; }
        set -- "$W"/c2/demo/cocotb2-demo/selftest/*/log-cocotb2.txt
        [ -f "$(dirname "$1")/trace-cocotb2/trace-results.xml.vcd" ] || {
            ls "$(dirname "$1")"; die "agentbench selftest:cocotb2 FAIL run 應落 trace-cocotb2/*.vcd"; }
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" feedback "$TPC" "$(dirname "$1")" > "$W/fb-c2.md" 2>&1 || {
            cat "$W/fb-c2.md"; die "agentbench selftest:feedback(真 cocotb2 run)應產生成力"; }
        for pat in '### count_five @21.00ns' '@20.00ns  clk=1 count=0x02 cnt=0x02' 'rst_n=1'; do
            grep -qF -- "$pat" "$W/fb-c2.md" || { cat "$W/fb-c2.md"; die "agentbench selftest:真 cocotb2 回饋應含「${pat}」"; }
        done
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$TPC" "$TPC/selftest/good.sv" \
            --agent selftest --results "$W/c2" > "$W/c2-good.log" 2>&1 || {
            cat "$W/c2-good.log"; die "agentbench selftest:cocotb2-demo good 解應 PASS"; }
        set -- "$W"/c2/demo/cocotb2-demo/selftest/*/result.json
        for rj in "$@"; do
            grep -q '"overall": "PASS"' "$rj" || continue
            "$STAGE_ROOT/bin/python3" "$AB/ab.py" feedback "$TPC" "$(dirname "$rj")" --out "$W/fb-c2-good.md" >/dev/null
            grep -qF '失敗情境' "$W/fb-c2-good.md" && { cat "$W/fb-c2-good.md"; die "agentbench selftest:PASS 的回饋不得帶失敗情境"; }
        done
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$TPC" "$TPC/selftest/bad.sv" \
            --agent notrace --results "$W/c2" --no-trace > "$W/c2-nt.log" 2>&1 && {
            cat "$W/c2-nt.log"; die "agentbench selftest:--no-trace 的 bad 解應 FAIL"; }
        set -- "$W"/c2/demo/cocotb2-demo/notrace/*/
        [ -e "$1/trace-cocotb2" ] && { ls "$1"; die "agentbench selftest:--no-trace 不得落追蹤檔"; }
        # (7) run --rounds 2(agent-in-loop):玩具 agent 第一輪交錯解 → FAIL → 回饋檔寫進
        #     work → 第二輪讀 AB_FEEDBACK 才改正解 → PASS;AB1b shim 計到 agent 的工具呼叫
        cat > "$W/toy_agent.sh" <<'EOF'
#!/usr/bin/env bash
# 玩具 agent:round 1 交錯解;之後只有讀到回饋檔才交正解(= 回饋有真的被消費)
mkdir -p solution
iverilog --version > /dev/null
if [ "${AB_ROUND:-1}" = 1 ]; then
    cat > solution/sum1to5.v <<'V'
`timescale 1ns/1ps
module sum1to5(input wire [3:0] n, output reg [7:0] y);
    always @* y = {4'd0, n} * 2;
endmodule
V
elif [ -s "${AB_FEEDBACK:-}" ]; then
    cat > solution/sum1to5.v <<'V'
`timescale 1ns/1ps
module sum1to5(input wire [3:0] n, output reg [7:0] y);
    integer i;
    always @* begin
        y = 8'd0;
        for (i = 1; i <= n; i = i + 1) y = y + i[7:0];
    end
endmodule
V
fi
EOF
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" run "$TP" --cmd "bash $W/toy_agent.sh" \
            --agent selftest --results "$W/rounds" --rounds 2 > "$W/rounds.log" 2>&1 || {
            cat "$W/rounds.log"; die "agentbench selftest:rounds 迴圈第二輪應 PASS"; }
        set -- "$W"/rounds/demo/sum1to5/selftest/*/rounds.json
        [ -s "$1" ] && [ -s "$(dirname "$1")/work/feedback.md" ] || {
            die "agentbench selftest:rounds 應留下 rounds.json 與 work/feedback.md"; }
        "$STAGE_ROOT/bin/python3" - "$1" <<'EOF' || die "agentbench selftest:rounds.json 應為 round1 FAIL → round2 PASS 且計到 iverilog"
import json, sys
r = json.load(open(sys.argv[1]))
h = r['rounds']
assert [(x['round'], x['overall'], x['class']) for x in h] == [
    (1, 'FAIL', 'tb-fail'), (2, 'PASS', 'pass')], h
assert h[0]['calls'].get('iverilog') == 1, h[0]
assert r['final']['overall'] == 'PASS' and r['feedback_level'] == 'assert', r
EOF
        # (8) run --rounds 2 但 agent 不吃回饋(true)→ 兩輪跑滿、仍 FAIL(迴圈不會假綠)
        if "$STAGE_ROOT/bin/python3" "$AB/ab.py" run "$TP" --cmd 'true' \
            --agent selftest --results "$W/rounds-noop" --rounds 2 > "$W/rounds-noop.log" 2>&1; then
            cat "$W/rounds-noop.log"; die "agentbench selftest:不吃回饋的 agent 兩輪後仍應 FAIL"
        fi
        set -- "$W"/rounds-noop/demo/sum1to5/selftest/*/rounds.json
        "$STAGE_ROOT/bin/python3" - "$1" <<'EOF' || die "agentbench selftest:不吃回饋應兩輪都 FAIL"
import json, sys
h = json.load(open(sys.argv[1]))['rounds']
assert [x['round'] for x in h] == [1, 2] and all(x['overall'] == 'FAIL' for x in h), h
EOF
        # (9) diff(SL4 A/B):舊 results(僅 good → PASS)vs 新 results(最新 = validity FAIL)
        #     → 逐題翻轉 PASS→FAIL 且 rc=1;自己對自己 = 零差、rc=0
        mkdir -p "$W/ab-old"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$TP" "$TP/selftest/good.v" \
            --agent selftest --results "$W/ab-old" > "$W/ab-old.log" 2>&1 || {
            cat "$W/ab-old.log"; die "agentbench selftest:diff 前置(good 解)應 PASS"; }
        rc_diff=0
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" diff "$W/ab-old" "$W" > "$W/diff.md" || rc_diff=$?
        grep -qF "PASS→FAIL 1(迴歸警報)" "$W/diff.md" || {
            cat "$W/diff.md"; die "agentbench selftest:diff 應報 1 題 PASS→FAIL"; }
        [ "$rc_diff" -eq 1 ] || die "agentbench selftest:diff 有 PASS→FAIL 時 rc 應為 1(得 $rc_diff)"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" diff "$W" "$W" > "$W/diff-self.md" || {
            cat "$W/diff-self.md"; die "agentbench selftest:diff 自己對自己應零差(rc 0)"; }
        grep -qF "diff 0 題:PASS→FAIL 0(迴歸警報)" "$W/diff-self.md" || {
            cat "$W/diff-self.md"; die "agentbench selftest:diff 自己對自己應為 diff 0 題"; }
        # (10) sweep:roots 內所有 pack 逐題跑 run(stub-copy 形 cmd)— FAIL 不中斷、
        #      結尾印依題分數(demo 4 題:sum1to5 / cocotb2-demo 無 public/src → validity;
        #      cid007 兩 demo 的 stub = before 設計 → 真跑 verifier 後 tb-fail)
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" sweep --roots "$AB/taskpack/demo" \
            --cmd 'mkdir -p solution; cp public/src/*.sv solution/ 2>/dev/null; true' \
            --agent selftest --results "$W/sweep" > "$W/sweep.log" 2>&1 || {
            cat "$W/sweep.log"; die "agentbench selftest:sweep 應跑完(rc 0)"; }
        grep -qF "sweep selftest:4 題:0 PASS / 4 FAIL|class:tb-fail:2,validity:2" "$W/sweep.log" || {
            tail -5 "$W/sweep.log"; die "agentbench selftest:sweep 應為 4 題 0 PASS(tb-fail ×2 + validity ×2)"; }
        # (11) selfcheck(agent 端自檢 / tool loop):對 lint 不乾淨的設計 → compile OK +
        #      lint FAIL 且診斷行 = 閘的行、私有 waiver 檔名不外露;自備 TB 的 sim 跑通並印
        #      TB 輸出;--tb 指向 private/ → 拒收 rc 2;--log 累計達 --budget → 拒絕執行 rc 2
        S="$W/sc"; mkdir -p "$S/sol" "$S/tb" "$S/good"
        cp "$AB/taskpack/demo/cid007-lint-demo/public/src/demo_lint.sv" "$S/sol/"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" selfcheck "$AB/taskpack/demo/cid007-lint-demo" \
            "$S/sol" --log "$S/calls.jsonl" --budget 6 > "$S/lint.log" 2>&1 && \
            die "agentbench selftest:selfcheck 對 lint 不乾淨的設計應 rc≠0"
        for pat in '## compile — OK' '## lint — FAIL' '%Warning-UNUSEDSIGNAL: demo_lint.sv'; do
            grep -qF -- "$pat" "$S/lint.log" || {
                cat "$S/lint.log"; die "agentbench selftest:selfcheck 應含「$pat」"; }
        done
        grep -qF 'lint_config.vlt' "$S/lint.log" && {
            cat "$S/lint.log"; die "agentbench selftest:selfcheck 不得外露私有檔名"; }
        cat > "$S/tb/mytb.v" <<'V'
`timescale 1ns/1ps
module mytb;
    reg [3:0] n;
    wire [7:0] y;
    integer i;
    sum1to5 dut(.n(n), .y(y));
    initial begin
        for (i = 0; i <= 5; i = i + 1) begin n = i[3:0]; #1; $display("n=%0d y=%0d", n, y); end
        $finish;
    end
endmodule
V
        cp "$TP/selftest/good.v" "$S/good/"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" selfcheck "$TP" "$S/good" --kind sim \
            --tb "$S/tb/mytb.v" --log "$S/calls.jsonl" --budget 6 > "$S/sim.log" 2>&1 || {
            cat "$S/sim.log"; die "agentbench selftest:selfcheck sim(自備 TB)應跑通"; }
        grep -qF 'n=5 y=15' "$S/sim.log" || {
            cat "$S/sim.log"; die "agentbench selftest:selfcheck sim 應印出 TB 輸出"; }
        rc_sc=0
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" selfcheck "$TP" "$S/good" --kind sim \
            --tb "$TP/private/tb_sum5.v" --log "$S/calls.jsonl" --budget 6 > "$S/priv.log" 2>&1 || rc_sc=$?
        [ "$rc_sc" -eq 2 ] || { cat "$S/priv.log"
            die "agentbench selftest:selfcheck 對 private/ 路徑應拒收(rc 2;得 $rc_sc)"; }
        grep -qF '拒收' "$S/priv.log" || { cat "$S/priv.log"; die "agentbench selftest:拒收應說明原因"; }
        # calls.jsonl 現有 4 行(compile + lint + sim + 拒收的 sim)→ --budget 4 即用盡
        rc_sc=0
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" selfcheck "$TP" "$S/good" --kind compile \
            --log "$S/calls.jsonl" --budget 4 > "$S/budget.log" 2>&1 || rc_sc=$?
        [ "$rc_sc" -eq 2 ] || { cat "$S/budget.log"
            die "agentbench selftest:selfcheck 預算用盡應拒絕執行(rc 2;得 $rc_sc)"; }
        grep -qF '呼叫預算已用盡(4/4)' "$S/budget.log" || {
            cat "$S/budget.log"; die "agentbench selftest:selfcheck 預算訊息應含已用次數"; }
        # (11b) selfcheck 非 HDL 題(spice):預設 kinds = 公開 deck 的 spice(不是恆 OK 的 compile);
        #      compile 對非 HDL 題標「不適用」而非 OK(2026-12-19 toolloop-2:analog 題「最後跑一次 sc」無實質檢查)
        AMUX="$AB/taskpack/adb/sky130-analog-input-mux-8to1-pvt"
        if [ -d "$AMUX/public/starter/testbench" ] && ls "$AMUX"/public/starter/testbench/*.spi > /dev/null 2>&1; then
            rm -rf "$S/asol"; mkdir -p "$S/asol"; cp "$AMUX/public/starter/circuit.spi" "$S/asol/"
            "$STAGE_ROOT/bin/python3" "$AB/ab.py" selfcheck "$AMUX" "$S/asol" --log "$S/acalls.jsonl" \
                > "$S/aspice.log" 2>&1
            grep -qF 'kinds=spice;' "$S/aspice.log" || { cat "$S/aspice.log"
                die "agentbench selftest:selfcheck 非 HDL 題預設應跑公開 deck 的 spice"; }
            grep -qF 'compile — OK' "$S/aspice.log" && { cat "$S/aspice.log"
                die "agentbench selftest:selfcheck 非 HDL 題不得報 compile OK"; }
            "$STAGE_ROOT/bin/python3" "$AB/ab.py" selfcheck "$AMUX" "$S/asol" --kind compile \
                --log "$S/acalls.jsonl" > "$S/acomp.log" 2>&1
            grep -qF 'compile — 不適用' "$S/acomp.log" || { cat "$S/acomp.log"
                die "agentbench selftest:selfcheck 非 HDL 題的 compile 應標不適用"; }
        fi
        # (12) 相對路徑 taskpack + 固定依賴源(sweep 帶相對 --roots 的實害:3 題的依賴源
        #      cp 不到 → 誤判 harness-error / compile-error):cvdp 第一個帶 srcs 的題以
        #      相對路徑跑 sweep → 必須是真的跑過 verifier 的 tb-fail(stub 從不 PASS)
        RELP=$("$STAGE_ROOT/bin/python3" - "$AB/taskpack/cvdp" <<'EOF'
import glob, os, sys, yaml
for tp in sorted(glob.glob(sys.argv[1] + '/*/')):
    y = yaml.safe_load(open(tp + 'task.yaml')) or {}
    if any(v.get('srcs') for v in y.get('verifiers', [])):
        print(os.path.relpath(tp.rstrip('/'), os.getcwd()))
        break
EOF
)
        [ -n "$RELP" ] || die "agentbench selftest:cvdp 面應至少有一題帶 srcs 依賴源"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" sweep --roots "$RELP" \
            --cmd 'mkdir -p solution; cp public/src/*.sv solution/ 2>/dev/null; true' \
            --agent selftest --results "$W/relpath" > "$W/relpath.log" 2>&1 || {
            cat "$W/relpath.log"; die "agentbench selftest:相對 --roots 的 sweep 應跑完"; }
        grep -qF "sweep selftest:1 題:0 PASS / 1 FAIL|class:tb-fail:1" "$W/relpath.log" || {
            cat "$W/relpath.log"
            die "agentbench selftest:相對路徑 pack 的依賴源不得失效(應為 tb-fail,非 harness-error / compile-error)"; }
        # (13) adb 回饋政策(ngspice-sky130):只回 verifier 自印的最終判定行與官方結構閘對交付檔
        #      的輸出;官方逐檢查 PASSED/FAILED 行(隱藏檢查名 + corner 參數)各級皆不回
        FR2="$W/fb-adb"; mkdir -p "$FR2/solution"
        cat > "$FR2/result.json" <<EOF
{"task": "x", "bench": "adb", "agent": "selftest", "ts": "20260101-000000-aaaa",
 "overall": "FAIL", "class": "tb-fail",
 "validity": [{"glob": "solution/circuit.spi", "verdict": "PASS"}],
 "metrics": [{"name": "ngspice-sky130", "verdict": "FAIL", "class": "tb-fail", "error": null,
              "value": 0.5, "unit": "checks-passed-fraction", "higher_is_better": true}],
 "budget": {"seconds_limit": 900, "wall": 1.0}, "solution": ["circuit.spi"]}
EOF
        cat > "$FR2/log-ngspice-sky130.txt" <<EOF
$FR2/solution/circuit.spi: netlist check passed
PASSED pvt_gain_probe: worst=-1.2dB at ss/1.62V/+125C/VCM=0.81V/S=4 (required <=-80dB)
FAILED hidden_probe_name: blocked: tt/1.80V/+40C/VCM=0.9V
FAIL checks=1/2 partial=0.5
EOF
        for lvl in assert outcome; do
            "$STAGE_ROOT/bin/python3" "$AB/ab.py" feedback "$TP" "$FR2" --level "$lvl" \
                > "$W/fb-adb-$lvl.md" 2>&1 || {
                cat "$W/fb-adb-$lvl.md"; die "agentbench selftest:feedback(adb,$lvl)應產生成力"; }
            grep -qF 'FAIL checks=1/2 partial=0.5' "$W/fb-adb-$lvl.md" || {
                cat "$W/fb-adb-$lvl.md"; die "agentbench selftest:adb 回饋應含最終判定行($lvl)"; }
            grep -qF 'netlist check passed' "$W/fb-adb-$lvl.md" || {
                cat "$W/fb-adb-$lvl.md"; die "agentbench selftest:adb 回饋應含結構閘輸出($lvl)"; }
            for pat in 'pvt_gain_probe' 'hidden_probe_name' 'ss/1.62V' 'PASSED' 'FAILED'; do
                grep -qF -- "$pat" "$W/fb-adb-$lvl.md" && {
                    cat "$W/fb-adb-$lvl.md"
                    die "agentbench selftest:adb 回饋($lvl)不得含隱藏檢查訊息「$pat」"; }
            done
        done
        #      交付檔的結構違規行(帶行號)= 交付檔診斷,各政策皆保留
        printf '%s\n' "$FR2/solution/circuit.spi:12: disallowed directive .param: .param x=1" \
            "$FR2/solution/circuit.spi: unknown subcircuit mymos: X1 a b c mymos" >> "$FR2/log-ngspice-sky130.txt"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" feedback "$TP" "$FR2" > "$W/fb-adb-struct.md" 2>&1 || {
            cat "$W/fb-adb-struct.md"; die "agentbench selftest:feedback(adb,struct)應產生成力"; }
        for pat in 'solution/circuit.spi:12: disallowed directive .param' 'unknown subcircuit mymos'; do
            grep -qF -- "$pat" "$W/fb-adb-struct.md" || {
                cat "$W/fb-adb-struct.md"; die "agentbench selftest:adb 回饋應含結構違規「$pat」"; }
        done
        # (14) verify 對不存在的 solution 路徑 = 用法錯:乾淨報錯 rc 2,不得吐 traceback
        rc_v=0
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$TP" "$W/does-not-exist" \
            --agent selftest --results "$W/nope" > "$W/nope.log" 2>&1 || rc_v=$?
        [ "$rc_v" -eq 2 ] || { cat "$W/nope.log"; die "agentbench selftest:不存在的 solution 應 rc 2(得 $rc_v)"; }
        grep -qF '路徑不存在' "$W/nope.log" || { cat "$W/nope.log"; die "agentbench selftest:報錯應說明路徑不存在"; }
        grep -qF 'Traceback' "$W/nope.log" && { cat "$W/nope.log"; die "agentbench selftest:用法錯不得吐 traceback"; }
        # (15) metric 層(契約 v2 §4.5 第 1 點):result.json 帶 value 的 metric → report 判定欄
        #      附數值、另出「metric 層平均」表;gate 欄不變(FAIL 仍是 FAIL)
        MR="$W/metric-results/adb/x/selftest/20260101-000000-aaaa"; mkdir -p "$MR"
        cp "$FR2/result.json" "$MR/result.json"
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" report --results "$W/metric-results" \
            > "$W/metric-report.md" 2>&1 || { cat "$W/metric-report.md"; die "agentbench selftest:report 應跑完"; }
        grep -qF 'ngspice-sky130=FAIL:0.5 checks-passed-fraction' "$W/metric-report.md" || {
            cat "$W/metric-report.md"; die "agentbench selftest:report 應在 metric 欄附數值與單位"; }
        grep -qF '| adb | selftest | ngspice-sky130 | 1 | 0.5000 |' "$W/metric-report.md" || {
            cat "$W/metric-report.md"; die "agentbench selftest:report 應出 metric 層平均表"; }
        grep -qF '1 PASS / 0 FAIL' "$W/metric-report.md" && {
            cat "$W/metric-report.md"; die "agentbench selftest:metric 數值不得改變 gate 判定"; }
        # (16) 平台閘:task.yaml `platforms:` 不含本機 → SKIP(rc 3、overall SKIP、不計分;run 連
        #      agent 都不跑);--allow-platform 強制評分照常(官方解 PASS);report 把略過題排除在
        #      PASS/FAIL 之外並標示
        PL="$W/pk-platform"; rm -rf "$PL"; cp -R "$TP" "$PL"
        PLAT_OTHER=linux; [ "$(uname -s)" = Linux ] && PLAT_OTHER=darwin
        printf '\nplatforms: [%s]\n' "$PLAT_OTHER" >> "$PL/task.yaml"
        rc_p=0
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$PL" "$PL/selftest/good.v" \
            --agent selftest --results "$W/plat-results" > "$W/plat-verify.log" 2>&1 || rc_p=$?
        [ "$rc_p" -eq 3 ] || { cat "$W/plat-verify.log"; die "agentbench selftest:平台限定的題在非支援平台應 SKIP(rc 3;得 $rc_p)"; }
        grep -qF 'SKIP(platform 不支援' "$W/plat-verify.log" || { cat "$W/plat-verify.log"; die "agentbench selftest:SKIP 應說明 platform 不支援"; }
        rc_p=0
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$PL" "$PL/selftest/good.v" \
            --agent forced --results "$W/plat-results" --allow-platform > "$W/plat-forced.log" 2>&1 || rc_p=$?
        [ "$rc_p" -eq 0 ] || { cat "$W/plat-forced.log"; die "agentbench selftest:--allow-platform 應照常評分(官方解 PASS;得 $rc_p)"; }
        rc_p=0
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" run "$PL" --cmd 'exit 0' \
            --agent runner --results "$W/plat-results" > "$W/plat-run.log" 2>&1 || rc_p=$?
        [ "$rc_p" -eq 3 ] || { cat "$W/plat-run.log"; die "agentbench selftest:run 對平台限定題應 SKIP(rc 3;得 $rc_p)"; }
        grep -qF 'agent 未執行' "$W/plat-run.log" || { cat "$W/plat-run.log"; die "agentbench selftest:平台略過時 agent 不應執行"; }
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" report --results "$W/plat-results" \
            > "$W/plat-report.md" 2>&1 || { cat "$W/plat-report.md"; die "agentbench selftest:report 應跑完"; }
        grep -qF '1 題(另 2 題平台略過,不計分):1 PASS / 0 FAIL' "$W/plat-report.md" || {
            cat "$W/plat-report.md"; die "agentbench selftest:report 應把平台略過題排除在 PASS/FAIL 之外"; }
        ok="agentbench selftest:good→PASS、bad→FAIL、run 無產物→FAIL、report 計數+依題、check 乾淨→PASS/植入→抓到、feedback 洩漏邊界(outcome/assert)、feedback 失敗情境(cocotb 追蹤 → 失敗點前頂層訊號變化;PASS / outcome 不帶;--no-trace 不落檔)、rounds 迴圈 FAIL→PASS+AB1b 計數、不吃回饋→仍 FAIL、diff A/B(PASS→FAIL=rc1/自比零差)、sweep 逐題掃描、selfcheck 自檢(編譯/lint 閘同判定/sim 自備 TB/private 拒收/預算拒收/非 HDL 題預設 spice)、相對 --roots 依賴源不失效、adb 回饋政策(最終行 + 結構閘;隱藏檢查不回)、verify 路徑報錯 rc 2、metric 層 report、平台閘(非支援平台 SKIP rc 3 不計分 / --allow-platform 照常)"
        if [ -n "${SKIP_ZONE:-}" ]; then printf 'SKIP %s(%s)\n' "$ok" "$SKIP_ZONE"
        else printf '\033[32mPASS\033[0m %s\n' "$ok"; fi
        ;;
    *) die "用法: agentbench.sh verify|run|feedback|selfcheck|report|sweep|diff|check|selftest ..." ;;
esac

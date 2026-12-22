---
name: eda-sim-tb
description: 模擬與 TB(test bench)慣例 — iverilog / vvp 與 Verilator 煙囪、同一次 sim 的 HDL 檔統一 timescale(外部題以 srcs 前導檔補)、cocotb 1.9.2 core pin 的 iverilog VPI env 三件組(PYTHONHOME / LIBPYTHON_LOC / COCOTB_RESOLVE_X)、cocotb 2.0.1 variant 的 runner 契約(PYGPI_PYTHON_BIN、COCOTB_TEST_MODULES / COCOTB_TOPLEVEL)、「產物寫檔再 grep」判定、iverilog exit status = 錯誤數、sim 閘的正控 / 負控。觸發時機:寫或除錯 TB、在本 repo 跑 iverilog / vvp / Verilator / cocotb、要為 verify.sh 新增 sim gate、轉錄或自檢 sim 型 benchmark(sim-iverilog / cocotb2 verifier)、遇到 timescale / SIGPIPE / results.xml / cocotb 版本問題時。
---

# eda-sim-tb — 模擬與 TB(test bench)慣例(iverilog / vvp / Verilator / cocotb 1.9 pin × 2.0 variant)

**心智模型:一個 sim 閘只有在「編譯、環境、判定行」三者都顯式時才可信。** iverilog 對 timescale 不一致**不報錯**(rc 0),
cocotb 少一個 env 就 `dlopen("")`,`cmd | grep -q` 在 pipefail 下會把紅燈變綠燈 — 編譯過 ≠ 模擬對 ≠ 判定對。
本 skill 的每條規則都對應 repo 裡的一次真實事故(fixture 檔內註解、`docs/pitfalls.md` 列、`docs/lessons.tsv` 帳本)與一個
可執行閘;分工:`eda-baseline` 管判準、`eda-bench-collect` 管收題,這支管「sim 面怎麼跑才不會假綠」。

## 鐵則(違反 = 事故重演)

1. **同一次 sim 的所有 HDL 檔共用一個 `timescale`(本 repo 慣例 `1ns/1ps`);不能改的外部 TB / DUT 以 task.yaml `srcs`
   前導一個只含 `` `timescale 1ns/1ns `` 的小檔**(sim-iverilog verifier 的 `AB_SRCS` = 編在 TB 之前的固定前導源,
   等義官方 `vcs -timescale=1ns/1ns`)。iverilog 對不一致**不報錯**:兩檔 timescale 不同 → rc 0、連 `-Wtimescale` 都靜默,
   只在判定行現形(時間差 1000 倍、功能對也 FAIL);TB 無 timescale + DUT 有 → 只有 warning
   `Found both default and explicit timescale based delays`,rc 仍 0;「無 timescale 的檔繼承前一檔」**取決於命令列順序**
   (同兩檔 `tb dut` 過、`dut tb` 不過);全部無 timescale → 精度落 1 s,cocotb 的 ns Timer 直接炸。
   TB 一律加上限 / `$finish` 預算(TB 無 timescale 時 `#100` = 100 s 對 5 ns 的 DUT = 2e7 個事件,模擬不會自己停)。
   *(tests/cocotb/cocotb_counter.v 檔內註解「timescale 必帶」;tests/serv/rtl/*.v 快照 17 檔統一補 timescale 與
   tests/serv/rtl/serv_state.v 的 `trap_pending` 前移 = 兩個 fixture-only patch,更新快照要重套;docs/pitfalls.md Phase 4
   「Unable to accurately represent 1(ns) … precision of 1e0」、Benchmark harness「TB 無 timescale、DUT 自帶 → 時間單位差
   1000 倍」;tools/agentbench/taskpack/rtllm/JC_counter/private/ts.v;tools/agentbench/verifiers/sim-iverilog.sh 檔頭;
   2026-12-23 本 skill 負控 N2 / N3 實證)*
2. **cocotb 跑法照抄 `tools/verify.sh` 的 cocotb 段(iverilog VPI 經典流),env 三件組一個都不能少:
   `PYTHONHOME=$STAGE_ROOT`、`LIBPYTHON_LOC`(darwin `libpython3.12.dylib` / linux `libpython3.12.so.1.0`)、
   `COCOTB_RESOLVE_X=ZEROS`;外加 `MODULE` / `TOPLEVEL` / `TOPLEVEL_LANG=verilog` 與
   `vvp -M "$SITE/cocotb/libs" -m libcocotbvpi_icarus`。** 缺 `LIBPYTHON_LOC` = cocotb gpi
   `Unable to open lib : dlopen(, …)`(空檔名);不帶 `COCOTB_RESOLVE_X` 而復位期間讀到 X =
   `Unresolvable bit in binary string: 'x'`。TB 取值走 `tests/serv/cocotb/serv_cocotb_test.py` 的 `_int()` 形
   (binstr 字串層 x/z→0),**勿對 BinaryValue 再取一次 `.value`**(iverilog VPI 下雙重包裝得 0);時脈手動產生且初始
   clk=0(await RisingEdge 卡在 X → vvp 立即退出);匯流排在 clk 低相位以「同一快照」讀 cyc/we/adr/dat。
   *(tools/verify.sh cocotb 段與 SERV cocotb gate;docs/pitfalls.md Phase 3「dlopen(, …)」列與 Phase 4 三列;
   tests/serv/cocotb/serv_cocotb_test.py;tests/cocotb/cocotb_counter_test.py;2026-12-23 本 skill 正控 P3 / 負控 N3)*
3. **cocotb 1.9.2 是 core pin、2.0.1 是評測層 variant(`_variants/cocotb2`,`PYTHONPATH` 前綴切換,不進 stage / pack)—
   不為了單一 benchmark 升 core pin。** 2.x 走 runner(`cocotb_tools.runner.get_runner("icarus")`,`build_dir` /
   `test_dir`;runner 自己補 `PYGPI_PYTHON_BIN` / `LIBPYTHON_LOC`,sim 產物落 `COCOTB_SIM_DIR`,TB 目錄要先進
   `sys.path`)。手動 vvp 流在 2.x 仍在,但 env 契約換名:`MODULE`→`COCOTB_TEST_MODULES`、`TOPLEVEL`→`COCOTB_TOPLEVEL`
   (舊名 = 硬錯誤 `RuntimeError … not defined`),再加 `PYGPI_PYTHON_BIN`(缺任一 = bootstrap `dlopen("")` 炸);
   VPI 載入面 `vvp -M … -m libcocotbvpi_icarus` 兩版相同。2.0 的 XUnit 不寫 testsuite 層 tests / failures / errors,
   判準 = 數 `<testcase>` 與其 `<failure>` / `<error>`;沒寫出 results.xml(例 TB import 失敗)= 記 0/1/1 = FAIL。
   1.9 時代 TB 原碼零改寫。
   *(docs/cvdp-plan-v1.md §3 E4b 鑑別筆記與 pin 決策 2026-12-13;tests/cocotb2_variant/test_min_cocotb2.py;
   tools/agentbench/verifiers/cocotb2.sh 鑑別筆記;tools/verify.sh cocotb2 variant gate;builder/cocotb2-variant.sh)*
4. **判定一律「產物寫檔,再對檔案 grep」;預期非零 rc 的指令用 `!` / `if` 接,不讓 `&&` 短路;永不
   `cmd | grep -q`、永不對帶 timeout 責任的監管者 `| head`。** common.sh 開 pipefail:`cmd | grep -q` 早退讓 cmd 吃
   SIGPIPE(141)蓋掉判定(ngspice 單跑過、verify 必紅;炸不炸是產能端 vs 消費端的賽跑,單跑重跑通過不是反證);
   `cmd > log && grep -q "^FAIL" log` 讓「負控必 FAIL」閘永遠紅;`ab.py … | head -1` 殺掉監管者 → 孤兒 vvp 燒 3 小時;
   `var="$(cmd | head -1)"` 是無聲死炸點(收尾 `|| true` + 空值檢查)。expect regex 寫 POSIX ERE(`[0-9]` 不是 `\d`:
   BSD grep 延伸、GNU grep -E 不認 → Linux 全測 310 題 good 解全 FAIL);iverilog 訊息的引號是兩個 ASCII backtick,
   寫 pattern 前先以位元組印出 log 行。
   *(AGENTS.md 鐵則 5;docs/pitfalls.md Phase 3 ngspice 列、測試 / 驗證基礎設施、Benchmark harness 的 SIGPIPE / 孤兒 /
   `\d` / 「負控必 FAIL」列;docs/lessons.tsv L0003 2026-12-14、L0038 2026-12-21;tools/agentbench/verifiers/sim-iverilog.sh
   檔內註解;tools/agentbench/taskpack_lint.py E8;2026-12-23 本 skill 負控 N4)*
5. **iverilog 的 exit status = 錯誤個數,不是 0 / 1**(帳本實測 rc 28 ↔ 28 個 syntax error;本輪 3 個壞行 → rc 4、
   1 個壞行 → rc 2):判失敗一律 `rc != 0`;`$fatal` 的 vvp 才是 1。`ab.py selfcheck` 的 `rc` 欄照此讀,記錄欄位的語義
   寫進契約,不讓讀表的人猜。
   *(docs/lessons.tsv L0023 2026-12-17;docs/self-improve-plan-v1.md §1.2 F22;docs/pitfalls.md Benchmark harness
   「rc: 28 / rc: 62」列;tools/agentbench/README.md selfcheck 段;2026-12-23 本 skill 負控 N5)*
6. **可重建的產物不進 git:`results.xml`(cocotb 每跑重生)、`.pyc` / `__pycache__`、`_simbuild`、run dir / trace VCD。**
   sim 產物一律落 `$WORK`(verify)/ `COCOTB_SIM_DIR`(runner)/ `mktemp -d "${TMPDIR:-/tmp}/ab-sim.XXXXXX"` 顯式模板沙箱
   (verifier;macOS 無模板的 `mktemp -d` 會忽略 TMPDIR 留殘骸),不落 repo 樹;audit 的模式閘全域抓 pyc / pycache /
   results.xml,追蹤了同樣紅燈。新 gate 的 run dir / log 路徑顯式加 `/`(`"${rd:?}/log-….txt"`)。
   *(docs/pitfalls.md Benchmark harness「results.xml 兩度被掃進 git」2026-12-20 與 macOS mktemp 列;AGENTS.md 鐵則 6 與
   工作流 B5;tools/audit-offline.sh;tests/cocotb2_variant/test_min_cocotb2.py 檔頭註解;tools/agentbench/verifiers/sim-iverilog.sh)*
7. **cocotb 閘要對路徑驗實體檔,不只驗 `import cocotb`**:setuptools 79 的 `setup.py install` 預設落 `.egg` 目錄 →
   `vvp -M "$SITE/cocotb/libs"` 找不到 `libcocotbvpi_icarus.vpi`;暖樹靠舊平鋪殘留蒙混,冷建 / `git archive` 冷樹才現形。
   core 走 `--single-version-externally-managed` 平鋪直裝 + site 層 `cocotb → cocotb-*.egg/cocotb` 連結;任何
   「驗證腳本依賴安裝佈局」的閘,fresh 冷樹要單獨驗一次。
   *(docs/pitfalls.md 建置期 python 2026-12-14 darwin 全量冷建首測列、Phase 7「u22gcc13 標準樹首跑」列;
   builder/pypkgs.sh cocotb 段;tools/verify.sh cocotb gate)*
8. **Verilator 的 lint 與 sim 分開判、各自落檔再 grep**:`--lint-only`(Ibex 加 `-Wno-fatal`,判 `^%Error` 零行)與
   `--binary --timing`(跑 `obj_dir/<top>` 判成功行);`-j N` 帶空格且 ≤ 16(`-j18` 報 Invalid option);SV 檔案清單
   package 先於使用者(`tests/ibex/ibex_core.f`),TB 的 core 實例名要是 `u_ibex_core`;iverilog / yosys 內建前端吃不下的
   現代 SV(port / parameter 宣告裡的套件限定型別)走 Verilator;iverilog 13 不支援 `bind`(VCD 用第二個 root `-s`)。
   *(tools/verify.sh Ibex 段;docs/pitfalls.md Phase 8 四列與 Benchmark harness「bind syntax error」列;
   tests/ibex/ibex_core.f;tests/ibex/tb_ibex_core.sv)*

## 標準動線

```bash
# (0) 環境:每個 shell 都要 — bash、stage PATH、shared-lib 路徑(tools/verify.sh 開頭同款)
bash -c 'set -e; source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH"; export DYLD_LIBRARY_PATH="$STAGE_ROOT/lib:${DYLD_LIBRARY_PATH:-}"; <你的命令>'
#   linux 改 LD_LIBRARY_PATH;多行 / 巢狀 shell 寫成腳本檔再 bash <file>(common.sh 含 set -e:要記錄紅燈後繼續就 set +e)
WORK="$(mktemp -d "${TMPDIR:-/tmp}/sim-tb.XXXXXX")"     # 顯式模板;產物不落 repo 樹

# (1) iverilog / vvp 煙囪(對應 verify 閘「iverilog/vvp counter sim」;寫檔再 grep)
iverilog -o "$WORK/sim_vvp" tests/counter.v tests/counter*_tb.v > "$WORK/sim.log" 2>&1 \
  && vvp "$WORK/sim_vvp" >> "$WORK/sim.log" 2>&1 \
  && grep -q "^PASS" "$WORK/sim.log" && echo "GATE=GREEN" \
  || echo "GATE=RED(見 $WORK/sim.log)"

# (2) Verilator(對應「verilator lint」+「verilator --binary counter sim」兩閘)
verilator --lint-only tests/counter.v --top-module counter > "$WORK/vlint.log" 2>&1 && echo "GATE=GREEN" || echo "GATE=RED(見 $WORK/vlint.log)"
verilator --binary --timing -Mdir "$WORK/vbuild" -o simv tests/counter.v tests/counter*_tb.v --top-module tb_counter > "$WORK/vbuild.log" 2>&1 \
  && "$WORK/vbuild/simv" > "$WORK/vsim.log" 2>&1 \
  && grep -q PASS "$WORK/vsim.log" && echo "GATE=GREEN" || echo "GATE=RED(見 $WORK/vbuild.log / vsim.log)"

# (3) cocotb 1.9.2(iverilog VPI 經典流 = tools/verify.sh cocotb 段;env 三件組 + MODULE / TOPLEVEL)
SITE_REL="$("$STAGE_ROOT/bin/python3" -c 'import sysconfig; print(sysconfig.get_path("purelib"))')"
case "$SITE_REL" in "$STAGE_ROOT"*) SITE="$SITE_REL" ;; /*) SITE="$STAGE_ROOT$SITE_REL" ;; *) SITE="$STAGE_ROOT/$SITE_REL" ;; esac
LIBPYTHON="$STAGE_ROOT/lib/libpython3.12.dylib"
if [ "$(uname)" != "Darwin" ]; then LIBPYTHON="$STAGE_ROOT/lib/libpython3.12.so.1.0"; fi   # if 形,不寫 `[ … ] && …` 單行
iverilog -g2012 -o "$WORK/cocotb_sim.vvp" tests/cocotb/cocotb_counter.v > "$WORK/cocotb_out.log" 2>&1 \
  && MODULE=cocotb_counter_test TOPLEVEL=cocotb_counter TOPLEVEL_LANG=verilog \
     COCOTB_RESOLVE_X=ZEROS PYTHONPATH="$SITE:$REPO_ROOT/tests/cocotb" PYTHONHOME="$STAGE_ROOT" LIBPYTHON_LOC="$LIBPYTHON" \
     vvp -M "$SITE/cocotb/libs" -m libcocotbvpi_icarus "$WORK/cocotb_sim.vvp" >> "$WORK/cocotb_out.log" 2>&1 \
  && grep -qE "PASS=1 FAIL=0" "$WORK/cocotb_out.log" && echo "GATE=GREEN" \
  || echo "GATE=RED(見 $WORK/cocotb_out.log)"
#   真設計版 = tools/verify.sh 的 SERV cocotb gate:tests/serv/rtl/*.v、MODULE=serv_cocotb_test、TOPLEVEL=serv_rf_top、
#   PYTHONPATH=…tests/serv/cocotb(同樣帶 COCOTB_RESOLVE_X=ZEROS 與 env 三件組)

# (4) cocotb 2.0.1 variant(runner 流 = tools/verify.sh「cocotb2 variant」閘;PYTHONPATH 前綴切換,產物落 COCOTB_SIM_DIR)
(cd tests/cocotb2_variant && COCOTB_SIM_DIR="$WORK/cocotb2-sim" \
   PYTHONPATH="$REPO_ROOT/_variants/cocotb2${PYTHONPATH:+:$PYTHONPATH}" \
   "$STAGE_ROOT/bin/python3" -m pytest test_min_cocotb2.py -q > "$WORK/cocotb2-min.log" 2>&1) \
  && grep -q "1 passed" "$WORK/cocotb2-min.log" && echo "GATE=GREEN" || echo "GATE=RED(見 $WORK/cocotb2-min.log)"

# (5) harness 面:ab.py verify 走 verifier(TB 唯讀、產物落 mktemp 沙箱、log 寫檔後 grep expect;good 解 rc 0、壞解 rc≠0)
output/stage/bin/python3 tools/agentbench/ab.py verify tools/agentbench/taskpack/demo/sum1to5 \
    tools/agentbench/taskpack/demo/sum1to5/selftest/good.v --agent gate --results "$WORK/res-sim"      # sim-iverilog verifier
output/stage/bin/python3 tools/agentbench/ab.py verify tools/agentbench/taskpack/demo/cocotb2-demo \
    tools/agentbench/taskpack/demo/cocotb2-demo/selftest/good.sv --agent gate --results "$WORK/res-c2"   # cocotb2 verifier

# (6) 本 skill 的正控(demo pack 兩個 sim 題 good → PASS、bad → FAIL)
PROVEN_PACKS=demo tools/baseline.sh proven --only controls --sample 4 2>&1 | sed $'s/\033\\[[0-9;]*m//g' | head -20
#   --sample 4 才涵蓋 cocotb2-demo 與 sum1to5(預設 --sample 1 只抽排序首題 cid007-lint-demo,碰不到 sim 題)
```

新增 sim gate 的接線(AGENTS.md 工作流 B):

- fixture 放 `tests/<area>/`,自含 + 離線;一個 `ok` / `bad` = 計數一項;區塊前 `guard <comps csv>`(缺組件 → SKIP 帶理由、不計 FAIL)。
- cocotb fixture:所有 rtl 檔統一 `timescale`;跑的時候帶 `COCOTB_RESOLVE_X=ZEROS`(鐵則 1 / 2)。
- 判定行照鐵則 4 寫(寫檔再 grep;負控用 `!` / `if`);**新閘必附負控**,預期 rc≠0 的指令不得坐在 `&&` 左側。
- 閘數變 → `tools/verify-gates.sh capture` 重捕登錄表(`tools/verify-gates.tsv`;verify.sh 尾端斷言會擋未重捕),
  新 gate 加完兩平台各跑一次全量 verify(單一指令層測試涵蓋不到 gate 的接管)。

## 驗證(正控 / 負控)

本節 = 2026-12-22 / 23 在 darwin arm64 對 stage(iverilog 13.0 stable、cocotb 1.9.2 core、variant cocotb 2.0.1)實跑;
Linux 面本輪未跑(兩平台判準見 `eda-baseline`)。

正控:

- P1 `PROVEN_PACKS=demo tools/baseline.sh proven --only controls --sample 4` →
  `PASS control   demo   cocotb2-demo   good  1s  solution:…/selftest/good.sv`、`PASS control   demo   sum1to5   good  0s  …good.v`、
  `== proven summary: 8 checks, 8 ok, 0 unexpected, 0 skip, 0 notrun ==`,rc 0(預設 `--sample 1` = `2 checks, 2 ok`,rc 0,但只測到 cid007-lint-demo)。
- P2 `output/stage/bin/python3 tools/agentbench/ab.py verify tools/agentbench/taskpack/demo/cocotb2-demo tools/agentbench/taskpack/demo/cocotb2-demo/selftest/good.sv --agent gate --results <tmpdir>`
  → `demo/cocotb2-demo/gate: PASS(cocotb2=PASS| wall 0.25s)`,rc 0。
- P3 標準動線 (3) 對 `tests/cocotb` → `** TESTS=1 PASS=1 FAIL=0 SKIP=0 …` → GATE=GREEN。
- P4 `tools/skill-lint.sh --file .agents/skills/eda-sim-tb/SKILL.md` → rc 0、無輸出。

負控(全部在 `mktemp -d` 暫存副本 / 暫存目錄;repo 樹零改動):

- N1(閘面,壞解必紅):把 `tools/agentbench/taskpack/demo/cocotb2-demo` 複製到暫存目錄、`selftest/good.sv` 覆寫成 `bad.sv` 內容,
  `output/stage/bin/python3 tools/agentbench/ab.py verify <tmpcopy> <tmpcopy>/selftest/good.sv --agent gate --results <tmpdir>` →
  **`demo/cocotb2-demo/gate: FAIL(cocotb2=FAIL| wall 0.39s)`**,rc 1;verifier log:`AssertionError: count = 00000010, expected 1`、
  `FAIL tests=1 failures=1 errors=0`。
- N2(鐵則 1,iverilog 13.0 實測;DUT = `always #5 out = ~out`,TB = 1ns/1ps 數 100 ns 內 toggles,10..40 = PASS):

  | 形 | iverilog | vvp 判定行 |
  |---|---|---|
  | tb 1ns/1ps + dut 1us/1ns(不同 timescale、無 override) | rc 0、無警告(加 `-Wtimescale` 仍靜默) | `FAIL toggles=1 at t=100000` |
  | tb 無 timescale + dut 1ns/1ps(RTLLM 形) | rc 0 + `warning: Found both default and explicit timescale based delays` | `FAIL toggles=1000 by t=0` |
  | tb 1ns/1ps + dut 無 timescale,順序 `tb dut` | rc 0(`-Wtimescale`:`timescale for dut inherited from another file`) | `PASS toggles=20` |
  | 同兩檔順序反轉 `dut tb` | rc 0 + 同上 warning | `FAIL toggles=1 at t=100000` |
  | **修法 A**:`ts.v`(只含 `` `timescale 1ns/1ns ``)前導 + 第 2 列的兩檔(srcs 形) | rc 0、無警告 | `PASS toggles=20` |
  | **修法 B**:兩檔同 1ns/1ps | rc 0、無警告 | `PASS toggles=20` |

- N3(鐵則 1 的 cocotb 面):把 `tests/cocotb/cocotb_counter.v` 的 `timescale 行刪掉後走標準動線 (3) → GATE=RED,
  decisive line **`ValueError: Unable to accurately represent 10(ns) with the simulator precision of 1e0`**(= pitfalls Phase 4 列的同款)。
- N4(鐵則 4,pipefail):第一次 `vvp -V 2>&1 | head -n 1` 當場 `[exit code: 141]`;原樣重跑 `PIPESTATUS=0 0`(18 行 < pipe buffer,
  賽跑沒觸發 — 單跑重跑通過不是反證)。確定性重現:`seq 1 200000 | head -n 1` → **`PIPESTATUS=141 0`**;寫檔形
  `seq 1 200000 > f; head -n 1 f` → rc 0。`cmd > log && grep -q "^FAIL" log` → 鏈 rc 1、grep 根本沒跑;`if ! cmd > log; then …` 才判到紅。
- N5(鐵則 5):`iverilog -g2012` 對 3 個壞行 → **rc 4**、1 個壞行 → **rc 2**、乾淨 → rc 0(不是 0 / 1,`rc == 1` 判法會漏)。

## 相關

- `eda-baseline`(判準:兩平台 green 才算 green、三件套與 proven 階梯、baseline 新鮮度)
- `eda-bench-collect`(收題:sim 型 benchmark 的轉錄與 fail-closed 自檢 — 官方解必 PASS、starter 必 FAIL)
- `eda-long-run-protocol`(長跑:全量 verify / baseline 一律 `tools/eda-run.sh` 掛 tmux;`| head` 早退的監管者面)
- 症狀索引:`docs/pitfalls.md`(Phase 3 / Phase 4 / 測試 / 驗證基礎設施 / Benchmark harness 各節);帳本 `docs/lessons.tsv`

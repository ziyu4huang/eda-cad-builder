# agentbench — agent 評測 harness(E1/AB1 骨架)

設計全文:[docs/agent-benchmarks.md](../../docs/agent-benchmarks.md) §4(隔離 /
預算 / 有效性先於分數 / 重現性)。本骨架 = AB1 的 harness 層;**題目轉錄
(VerilogEval/CVDP 公開集)= AB1b,走鐵則 3 產生器 → committed taskpack,不在骨架內**。

## 契約

```
tools/agentbench/
  agentbench.sh            # 入口:verify / run / feedback / selfcheck / report / sweep / diff /
                           #      check / selftest(環境層)
  ab.py                    # 核心:task.yaml、validity 閘、verifier 編排、result.json、
                           #      run --rounds(agent-in-loop)+ AB1b 呼叫計數 shim、
                           #      feedback(洩漏受限回饋包)、selfcheck(agent 端自檢 / tool loop)、check(AB5 污染檢查)
  taskpack/<bench>/<task>/ # task.yaml + public/(agent 可見)+ private/(verifier 專用)
  profiles.d/*.yaml        # 工具鏈 profile(現只有 core;variants 進來加檔不動舊檔)
  verifiers/*.sh           # 每種指標一個可獨立執行的 verifier(sim-iverilog、cocotb2、
                           # cid007-synth、cid007-lint、ngspice-sky130、orfs-sky130;
                           # 各支表頭 = env 契約與判準)
  verifiers/adb/           # ADB 官方 /opt/analog-arena 原文(check_circuit.py + PDK subckt
                           # 白名單 + 網表指南,Apache-2.0)+ ngspice shim / adb_deckfix.py
                           # (容器路徑解析層)+ judge.py(判定層;`--selfcheck` = verify gate)
  adb_transcribe.py        # ADB 轉錄核心(AST 角色分析;tools/make_adb_taskpack.sh 驅動)
  results/                 # 每次 run 一個目錄(gitignored;摘要進 docs/ 由 report 產)
```

`task.yaml` 欄位:`task/bench/profile/platforms[]/budget.seconds/verifiers[](tb、top、dut
glob、expect;cocotb2 另吃 params/param_sweep/plusargs/srcs、ngspice-sky130
另吃 ports(僅供參照)、orfs-sky130 另吃 srcs;sim-iverilog 的 srcs = 編在 TB 之前
的固定前導源檔)/validity[](glob)/hidden[]`。`platforms`(可選;`sys.platform` 名,如
`[linux]`)= **平台閘**:題目只在列出的平台計分,其他平台 verify/run/sweep 一律
`SKIP`(overall `SKIP`、class `platform`、rc 3;verifier 與 agent 都不跑、不計分)—
用於量測結果隨平台數值而變的題;`--allow-platform`(或 env `AB_ALLOW_PLATFORM=1`)強制
照常評分,只供產生器自檢 / 對照實驗。
見 `taskpack/demo/sum1to5/task.yaml`。題目集:

- `taskpack/cvdp/` = **CVDP 全量 268 題**(2026-12-13 轉錄 209 題;2026-12-14 SL2
  轉錄自檢 209→208(新拒 7 + 解鎖 6)→ SL3 解鎖 208→268:決定性評估器 +20 題
  (seeded RNG 固定展開 + 白名單算式,SEED=20261214)+ cid007 synth/lint face
  +40 題(synth 16 / lint 21 併 cocotb2 / lint-only 3;`tools/make_cvdp_taskpack.sh`
  決定性轉錄;302 題可機判面,34 題拒收全歸類;cocotb2 verifier =
  cocotb 2.0.1 variant × icarus runner,results.xml 機判;cid007-synth/lint =
  官方 compose 第二 service 的轉錄,before 重 synth 基線對策 = 已記差異;
  **AB2 驗收 = stub-copy 兩次 run 零差 + 分數檔 docs/agentbench-cvdp-baseline.md**)
- `taskpack/veriscope/` = **VeriScope 全量 501/568 題**(2026-12-16 轉錄;`tools/make_veriscope_taskpack.sh`
  決定性轉錄;67 題拒收全歸類 = 61 退化 TB(TB 不例化 DUT,交什麼都過)+ 6 dataset
  缺陷(4 保留字/非法識別字埠、2 TB 要求 problem.md 未宣告的埠 — 黑盒不可解);
  sim-iverilog verifier = self-checking TB 的 `TEST PASSED` 機判;白盒 TB 題(TB 引用
  DUT 內部訊號)以「介面自檢 stub 不適用」已記差異收題,官方 weight_functional < 1.0
  的題 = comparable: partial,reference.v 官方抽空、CC BY 4.0,見各 pack NOTICE.md)
- `taskpack/sky130/` = AB3 自建題(CLOSER 格式;ORFS sky130hd/gcd 後端收斂,
  orfs-sky130 verifier = 全流程 + Magic DRC + WNS 三閘)
- `taskpack/adb/` = **Analog Design Bench 50/50 題**(2026-12-17;`tools/make_adb_taskpack.sh`
  + `adb_transcribe.py` 決定性轉錄;來源快取 `vendor/src/adb-fixture/`;其中 **3 題
  `platforms: [linux]`** = 只在 Linux 計分,見下)。private/ = 官方
  verifier image 內容鏡像(該題 tests/Dockerfile 的 COPY 行為準):`gate.sh` ≡ 容器
  `/tests/test.sh`、`verify.py` → `checks.py`、`bin/` ≡ `/usr/local/bin`;只改寫容器
  路徑 — Python 以 AST 做**角色分析**(定義 / 路徑位置 → harness env;needle 位置 =
  bench 原文替換鍵、`re.*` pattern、dict key、helper 引數位置的 deck 指引 f-string
  → 保留容器路徑字面值),shell 引號感知改寫;殘路徑 / 形態不明 fail-closed。
  ngspice-sky130 verifier = 執行官方 gate(結構閘 = 官方 `check_circuit.py` 原文,逐題
  旗標在 gate.sh)+ 讀官方產物 `reward.json`:**solved ⇔ tests_passed == tests_total**
  (官方定義),`partial` 進 metric 層;deck 裡未經 verify.py 替換的容器路徑由
  `verifiers/adb/ngspice` shim 解析。官方 solution = `selftest/good`(產生器雙向自檢:
  官方解必 PASS、starter 必 FAIL)。**兩個工具鏈 / 平台事實**(決定題目怎麼計分):
  (i) 官方 ngspice binary 連 `libfftw3` — suite 已 vendor fftw 3.3.11 並讓 ngspice
  `--with-fftw3`(verify gate「ngspice fft 走 FFTW」對拍;無 FFTW 的內建 FFT 對 1 V
  正弦峰值低估 8%、洩漏高 6×,頻譜類簽核不可比);(ii) 官方數字定義在 Linux/glibc —
  macOS 的 libc 亂數流 / libm 收斂路徑使 3 題的官方參考解只在邊際檢查不過,這 3 題
  標 `platforms: [linux]`(`adb_transcribe.py` 的 `PLATFORM_ONLY`:證據 + 自檢 — 非支援
  平台預設 SKIP、`--allow-platform` 強制評分時正控必 FAIL,否則限定過期須除名)。
  `DYNAMIC_REJECT`(整題不產出)目前為空。預算 900s = 最慢正控 wall(darwin 190s)的
  4.7×。**授權:內容 CC-BY-NC-4.0**(商業使用需書面許可 — 見各 pack NOTICE.md)。
- `taskpack/rtllm/` = **RTLLM 48/50 題**(2026-12-17 收 40、2026-12-20 回收 8;`tools/make_rtllm_taskpack.sh`;MIT;
  來源 `vendor/src/rtllm-fixture/`)。sim-iverilog verifier 機判 `Your Design Passed`
  (官方 = vcs + 輸出含 Pass/pass);`srcs: private/ts.v` = 官方 `-timescale=1ns/1ns` 的
  等義前導檔。2026-12-20 回收 8 題(通則 `$readmemh` 內聯 ×4、逐題表 TB_FIXES ×2、
  REF_TOP_RENAME ×2;均記錄於轉錄器與 NOTICE)。2 題維持拒收 = radix2_div(官方參考解
  真算錯)、ring_counter(TB 無條件印 Passed,無鑑別力);另 3 題官方
  makefile 的 TEST_DESIGN 打錯字(描述與 TB 一致 → 照收,NOTICE 記差異)
- `taskpack/verilogeval/` = **VerilogEval 310/312 題**(2026-12-20;NVlabs,MIT;`tools/make_verilogeval_taskpack.sh` +
  `tools/agentbench/verilogeval_transcribe.py`;來源 `vendor/src/verilogeval-fixture/` @ c498220d)。兩種形態:
  spec-to-rtl 154/156、code-complete 156/156;sim-iverilog 判 agent 的 TopModule 對隱藏官方
  RefModule 等價(`Mismatches: 0 in N samples`)。拒收 2 = spec-099(上游 ref/TB 埠不符)、
  spec-131(prompt 未指名 TopModule)。verify 抽樣閘 ×4(spec-001-zero / cc-001-zero 各 good + stub)。
- `taskpack/fveval/` = **FVEval 262/379 題**(2026-12-20;NVlabs,Apache-2.0;`tools/make_fveval_taskpack.sh` +
  `tools/agentbench/fveval_{desugar,transcribe,verifier}.py`;來源 `vendor/src/fveval-fixture/` @ 141afe7d)。
  只收 NL2SVA 面(機器 212/300、人寫 50/79);verifier `fveval-pec` = yosys/sby 無界等價證明
  (agent 斷言 ⇔ 隱藏參考斷言;上游 Jasper PEC 語義的開源重實作)。交付檔名固定
  `solution/assertion.sva`;支援片段外的斷言判 FAIL。拒收 / 不收見 `taskpack/fveval/REJECTS.txt`
  (靜態 105 題;design2sva 192 題無參考解且上游 TB 用 `bind`)。verify 抽樣閘 ×3。
- `taskpack/correctbench/` = **CorrectBench 153/156 題**(2026-12-20;AutoBench,MIT;`tools/make_correctbench_taskpack.sh` +
  `tools/agentbench/correctbench_{transcribe,verify,selftest}.*`;來源 `vendor/src/correctbench-fixture/` @ a2dcd360)。
  agent 交付 testbench;verifier `correctbench` = Eval1(golden DUT 必過)+ Eval2(逐 mutant 與
  golden TB 判決一致)。拒收 3 題見 `taskpack/correctbench/REJECTS.md`(golden TB 無鑑別力)。
  verify 抽樣閘 ×3。
- `taskpack/hls-eval/` = **HLS-Eval 15 題**(2026-12-20;sharc-lab;`tools/make_hls-eval_taskpack.sh` +
  `tools/agentbench/hls-eval_{transcribe.py,verify_hlscpp.sh}`;來源 `vendor/src/hls-eval-fixture/` @ abb96f8b,
  AGPL-3.0 快取照原樣保留)。verifier `hlscpp-run` = 官方 self-checking C/C++ TB 編譯 + 執行 rc==0
  (上游 exit_code 語義;不需 Vitis)。只收 machsuite + llm4pqc;QoR 面需商用 HLS 不收。
  verify 抽樣閘 ×4。
- `taskpack/floorset/` = **FloorSet 11 題**(2026-12-20;IntelLabs;`tools/make_floorset_taskpack.sh` +
  `tools/agentbench/floorset_{pth,geom,transcribe,verifier}.py`;來源 `vendor/src/floorset-fixture/` @ 62734a5c)。
  FloorSet-Lite validation 面(ICCAD 2026 contest 語義);verifier `floorset-cost` = 硬約束 +
  HPWL / 面積門檻 + soft violations(純 python 幾何引擎)。交付檔名固定 `solution/floorplan.json`。
  verify 抽樣閘 ×3。- `taskpack/cvdp_agentic/` = **CVDP agentic / heavy 162 題**(2026-12-20;`tools/make_cvdp_agentic_taskpack.sh` +
  `tools/agentbench/cvdp_agentic_*.py`;來源 = CVDP v1.1.0 的兩個 no_commercial agentic 分集)。
  多檔任務:`public/` = 起始檔,agent 交付新增 / 修改的檔到 `solution/`(保留相對路徑);
  verifier `cvdp-agentic` 疊合後跑官方 harness(cocotb 2.0.1 variant)。**無正控**(上游無參考解),
  驗證 = 起始 / 空交付必 FAIL。heavy 的 git bundle 未進 git(見 `vendor/src/cvdp-fixture/PIN-agentic.txt`)。

- `taskpack/netlistbench/` = **NetlistBench 2342 題**(2026-12-20;WoshiMayou;`tools/make_netlistbench_taskpack.sh` +
  `tools/agentbench/netlistbench_{transcribe,judge,selftest}.py`;來源 `vendor/src/netlistbench-fixture/` @ 413c56f4)。
  網表編輯 1542 / 等價判斷 100 / 結構識別 700;verifier `netlistbench-oracle` = 重用上游官方
  oracle(純標準庫)。交付檔 `solution/answer.sp` 或 `answer.txt`(依題型)。verify 抽樣閘 ×4。
- `taskpack/rtlbenchls/` = **RTL-BenchLS Direct 603 題**(2026-12-20;hkust-zhiyao;`tools/make_rtlbenchls_taskpack.sh` +
  `tools/agentbench/rtlbenchls_{fixture,transcribe,verifier}.py`;官方評分器原文在 `vendor/src/rtlbenchls-fixture/`,
  30.6 MiB 追蹤式修剪)。生成 9 / 補全 191 / 除錯 403;verifier `rtlbenchls` = 官方 `artifacts.py stage` +
  Yosys 內建 `read_slang`(經 `rtlbenchls-shim/yosys` 濾掉 `-m` 外掛);交付檔 `solution/design.v`。
  選題 692(授權查證)→ 雙向自檢後收 603,拒收 89 題留痕於 pack 的 `REJECTS.md`(評分器自己 hold =
  證明未完成,連官方負控都判不出)。全數題 ab.py 正控 PASS / 起始檔 FAIL(603/603);verify 抽樣閘 ×2。







cid007 面(CVDP 官方 docker-compose 第二 service 的轉錄;SL3-B)— verifier 契約:

- `cid007-synth` — `tb: private/face`(synth.tcl 官方原文僅路徑前綴改寫 +
  synth.judge 逐題判準軸 + before/ 起點快照)+ `srcs`(固定依賴);同一份 tcl 以
  本工具鏈綜合 before / agent 解,比最後一個 stat 區塊(MODE percent / any-pct /
  any / none;`.env` 官方基線僅供查 = 已記差異);log 行 `PASS cid007-synth …` /
  `FAIL: cid007-synth …`(tb-fail)/ `HARNESS cid007-synth …`(harness-error)。
- `cid007-lint` — `tb: private/face`(lint_config.vlt 官方 waiver 原樣)+ `srcs`;
  官方指令原樣 `verilator --lint-only -Wall -Wno-EOFNEWLINE`,rc 判準(verilator
  版本差異 = 已記差異);log 行 `PASS cid007-lint` / `FAIL: cid007-lint verilator rc=<n>`。

## 隔離規則(已實作)

- agent(`run --cmd`)的沙箱 = `rundir/work/`,只有 `public/` 副本 + 它自己的產物;
  `private/`(TB)永不進 work。
- verifier 讀 TB 用**唯讀絕對路徑**(`AB_TB`),不吃 cwd 副本;agent 自報一律不算,
  PASS/FAIL 由 verifier 重算。
- validity 閘(dut glob 有檔)不過 → overall FAIL,**verifier 一個都不跑**。

## 回饋通道與 agent-in-loop(`feedback` / `run --rounds`;2026-12-16 SL5 落地)

- **`ab.py feedback <taskpack> <verify run dir> [--out F] [--level L]`** = 由
  `result.json` + `log-*.txt` 產回饋包(markdown)。白名單 default-deny,等級:
  - `outcome` — 只回判定面:verifier 腳本自印的判定行/擷取片段、cocotb 測例名稱 +
    通過/失敗、交付檔(`solution/`)的編譯/lint 診斷。
  - `assert`(預設)— outcome + TB 的失敗訊息:cocotb 警示/錯誤級日誌行、traceback
    末行的 assertion 訊息、TB 自印的 FAIL 行(= 自己跑 TB 會看到的失敗輸出;單一
    巨型測例的題只有這級才可行動)。
  - **失敗情境**(`assert` 級、cocotb 面、verifier FAIL 時;2026-12-19 SL5-b ③):verifier 每次模擬
    落一份 VCD 到 run dir 的 `trace-cocotb2/`(`$dumpvars(1, <top>)` = 交付設計的**頂層訊號**:
    埠 + 頂層內部訊號;子模組內部不傾印),log 以 `AB-TRACE-BEGIN/END` 分段;回饋對每個失敗測例
    (最多 3 個)列「失敗時刻前最後 24 個變化點」= agent 可在自己的 TB 重現的刺激面。
    邊界:輸入 = TB 給的刺激、輸出 = agent 這一版的輸出、訊號名 = 它自己的識別字;不含 TB
    原始碼 / 私有名 / 期望值。`outcome` 級與 PASS 的 verifier 不回;`verify/run/sweep --no-trace`
    不落 VCD(落盤量 / 速度對照用)。iverilog 13 無 `bind` → dump 模組以第二個 root(`-s ab_dump`)
    進樹、路徑走 `+ab_trace` plusarg;runner 關 waves 時 vvp 尾帶 `-none` 會連 `$dumpfile`
    一起停 → driver 以 PATH 前置的 vvp 包裝濾掉該旗標。
  - 恆定不進:TB 原始碼、traceback 細節(`+ where …`)、INFO 級 TB 日誌、私有檔名/識別字
    (AB5 同一套 `_check_pack_names` 再濾一道);測例名稱去掉模組限定詞(= hidden TB
    檔名 stem)。各 verifier 行政策見 `ab.py` `_FB_POLICY`(未知 verifier 走最嚴)。
  - **adb 政策**(ngspice-sky130):只回 verifier 自印的最終判定行(`FAIL checks=k/n
    partial=x` / `HARNESS`)與官方結構閘對交付檔的輸出(= agent 在官方環境自己跑 checker
    的等價資訊);**官方逐檢查 `PASSED/FAILED <check>: <message>` 各級皆不回** — 隱藏
    檢查名 + PVT/corner 參數,官方 agent 看不到。
- **`ab.py run … --rounds N`** = agent-in-loop:FAIL 時把回饋包寫進 `work/feedback.md`
  再跑一輪 `--cmd`(agent 讀 env `AB_FEEDBACK` / `AB_ROUND` / `AB_ROUNDS`);最終判定 =
  最後一輪。回合紀錄 = run dir 的 `rounds.json`(每輪 overall/class/calls/verify 路徑
  + `feedback_level`)。**外部 LLM agent** 走同一條路:`verify` → `feedback` → 重派 →
  `verify`,只是迴圈在 repo 外的 runner。
- **分數檔必須標 feedback level**:單發(`single-shot`)、`outcome`、`assert` 是三種
  不同協定,`comparable: no`,不可混比。

## agent 端自檢(`selfcheck`;tool loop;2026-12-17 SL5-b ①)

`ab.py selfcheck <taskpack> <solution> [--kind K]... [--tb F]... [--deck F]
[--budget N] --log F.jsonl` = agent 在一輪內自己跑的檢查面,**只含不需要隱藏 TB 的
資訊**(隱藏 TB 資訊仍只經 feedback 通道 = 洩漏邊界不變):

- `compile` — `iverilog -g2012` 純編譯(交付檔 + 固定依賴;不指定 top → 上層模組也
  展開);語法 / 寬度 / 宣告錯。
- `lint` — 題目有 `cid007-lint` 閘時:同一條 verilator 指令(私有 waiver 不外露),
  回診斷行 = 閘的行。
- `synth` — 題目有 `cid007-synth` 閘時:同一份官方 synth.tcl 的判定數字(cells / wires
  改善率)+ 通用流的逐細胞型別統計(synth 前粗粒度 `$add/$mul/$dff…`、synth 後閘級;
  與閘不同流 → 僅供定位「面積從哪來」)。
- `sim` — agent 自備 TB(`--tb F`,可多個;`--` 之後交給 vvp):iverilog + vvp,60s 上限,
  回輸出尾段;TB 自行以 `$fatal` / `$finish` 決定 rc。
- `spice` — `public/starter/testbench/*.spi` 公開 deck 或 agent 自備 `--deck`:
  `/opt/sky130/…lib.spice` → stage PDK 模型庫、`/app/circuit.spi` → 交付網表,`ngspice -b`。
  **非 HDL 題的預設 kinds**(不帶 `--kind`)= 公開 deck 的 `spice`(有 public deck 時);
  `compile` 對非 HDL 題標「不適用」而非 OK(2026-12-19)。
- **不跑**私有 TB 的 verifier(cocotb2 / ngspice-sky130 / orfs-sky130);`--tb` / `--deck`
  指向 `private/` 路徑 → 拒收(rc 2);輸出行過 feedback 的白名單 + 私有識別字過濾。
- **呼叫預算**:每次呼叫每個 kind 記一行 JSON 到 `--log`(必填絕對路徑);累計達
  `--budget`(預設 20)即拒絕執行(rc 2)= AB1b 的 agent 端工具計數。rc:全乾淨 0 / 有
  FAIL 1 / 拒收或預算用盡 2。
- **log 欄位**:`kind` / `ts`(`YYYYMMDD-HHMMSS`)/ `wall`(秒)/ `rc`。`rc` 是該 kind
  的原始回傳值,**不是 0/1**:compile / sim 記 iverilog 的 exit status(= 錯誤個數,
  實測 28 個 syntax error ↔ `rc: 28`)、逾時 124、sim 的 vvp rc 依 TB 的 `$fatal` /
  `$finish` 而定(lint / synth / spice 已正規化為 0/1)→ 統計「有沒有過」一律看
  `rc != 0`。

預設 kinds = `compile` + 題目有的 `lint` / `synth` 閘。外部 agent 的任務書用一層包裝
(把 `--tb` 相對路徑轉絕對、綁 `--log` / `--budget`)交給 agent,agent 不必知道 taskpack 路徑。

## metric 層(契約 v2 §4.5 第 1 點;2026-12-17 落地)

verifier「可選」寫 `rundir/metric-<verifier>.json` = `{value, unit, higher_is_better,
detail}`(ab.py 以 `AB_METRIC` 給路徑)→ 併進 `result.json` 的該筆 metric(`value/unit/
higher_is_better/detail`),**不影響 gate**(overall 仍只看 verifier rc;不過閘也記 =
部分給分面)。`report` 的 metrics 欄附 `name=FAIL:0.5 <unit>`,另出「metric 層平均」表
(按 bench × agent;診斷用,非 pass)。現用者:ngspice-sky130(value = 官方 `partial`)。

## 預算(骨架現況)

`budget.seconds` 由 ab.py 強制(subprocess timeout)+ 逐 verifier 記錄秒數進
result.json;**工具呼叫計數 shim(AB1b)已落地**:`run` 的 agent 子程序 PATH 前面掛
`rundir/shim/`(iverilog/vvp/verilator/yosys/sta/openroad/ngspice/magic/netgen/klayout
各一支轉呼腳本,呼叫一次記一行 `rundir/calls.log`),每輪統計 `calls:{tool: n}` 進
`rounds.json` 與 verify 的 notes;verifier 不經 shim(只量 agent)。

## selftest(verify gate)

`agentbench.sh selftest` = 十八斷言:good 解 → PASS、bad 解 → FAIL、run 無產物 →
validity FAIL、report 計數 + 依題視圖、check 汙染檢查(乾淨目標 → PASS、植入私有名 →
抓到)、feedback 洩漏邊界(合成 log:判定面會進,TB 原始碼/traceback/私有識別字不進;
assert 級才含 TB 失敗訊息)、feedback 失敗情境(合成 VCD:失敗測例對到該跑的追蹤、依宣告序
列變化點,outcome 級與標記行 / rundir 路徑不進;真 cocotb2 管線:FAIL 落 `trace-cocotb2/*.vcd`
且回饋帶情境、PASS 不帶、`--no-trace` 不落檔)、`run --rounds 2` 迴圈(玩具 agent 第一輪錯解 → 回饋 →
第二輪正解 PASS,且計到 iverilog 呼叫)、不吃回饋的 agent 兩輪仍 FAIL、diff A/B
(舊 PASS → 新 FAIL 報 1 題迴歸 rc 1;自比零差 rc 0)、sweep 逐題掃描(demo 4 題
0 PASS,tb-fail ×2 + validity ×2)、selfcheck 自檢(lint 不乾淨的設計 → compile OK +
lint FAIL 且診斷行 = 閘的行、私有 waiver 檔名不外露;自備 TB 的 sim 印出 TB 輸出;
`--tb` 指向 private/ → rc 2;`--log` 達 `--budget` → rc 2)、相對 `--roots` 的 sweep
對帶 `srcs` 依賴源的題仍是 tb-fail(pack 路徑一律絕對化;相對路徑曾讓依賴源 cp 不到 →
誤判 harness-error / compile-error)、ADB 回饋政策(ngspice-sky130:只回最終判定行與
結構違規;官方逐檢查 `PASSED/FAILED <check>` 與隱藏檢查名 / corner 參數不進回饋包)、
`verify` 對不存在的 solution 路徑回 rc 2 + 一行訊息(不拋 traceback)、metric 層
(verifier 寫 `AB_METRIC` JSON → result.json `metrics[].value/unit`;report 印
`FAIL:0.5 checks-passed-fraction` 與「metric 層平均」表)、平台閘(`platforms:` 不含本機
→ verify/run SKIP rc 3 且 agent 不執行、report 把略過題排除在 PASS/FAIL 之外;
`--allow-platform` 照常評分)。
吃 `taskpack/demo/sum1to5/selftest/{good,bad}.v`。結果丟 `_builds/agentbench-selftest/`
(不汙染 results/)。

## report(分數視圖)

`report` 先列每次 verify 一列(`N run:`)、再列**依題分數**:每 `bench/task/agent`
取最新 result.json(= 最終落盤態;重驗、多回合不重複計題)→ `N 題:P PASS / F FAIL|
class:…`;`harness-error > 0` 時印警告(該 results 目錄不得宣稱能力分數)。

## 基線掃描與 A/B 對照(`sweep` / `diff`;SL4 協定)

- **`ab.py sweep --roots DIR… --cmd '<agent 指令>' --agent <name> --results DIR`** =
  roots 內所有 taskpack 逐題 `run`(逐題 FAIL 不中斷;結尾一行依題分數 + class 分布)。
  stub-copy 基線的指令 = `mkdir -p solution; cp public/src/*.sv solution/`
  (無 `public/src` 的題 = 無產物 → validity FAIL)。**從 repo 即可重現**分數檔的
  「兩次 run 零差」驗收,不再依賴 repo 外的臨時腳本。
- **`ab.py diff <results 舊> <results 新>`** = 兩個 results 的依題分數逐題 diff
  (overall / class / 各 verifier 判定);rc 1 = 有 `PASS→FAIL`(迴歸警報),其餘 0。
- **SL4 協定(harness 或 taskpack 有變更就做)**:① 舊版結果為 A(分數檔或舊
  results 目錄)② 新版對**同一測量面**跑 `sweep` / `verify` 為 B ③ `diff A B`,
  摘要落 [docs/baseline-metrics.md](../../docs/baseline-metrics.md) §6 —
  `PASS→FAIL` 必須解釋或回滾 ④ 工具鏈有動才另附 build wall-time 對照。

## check(AB5 汙染檢查,verify gate)

`agentbench.sh check` = taskpack 的**私有題識別字**(hidden 清單缺列時退掃
`private/` 樹的檔名去副檔名 + hidden `.v/.sv` 內的 module 宣告名;長度 ≥8 濾通用
短名)對 `.agents/skills/` 全量 grep — 零外洩才算綠(`POLLUTE <name> @ <path>:<line>`
逐筆點名)。掃描面破損(無 pack / 無識別字 / 無掃描目標)一律 FAIL,不靜默放行。
「文件」面(§4.4 的 skill / few-shot / 文件三處)不在自動掃描內 — 收題時人工把關,
避免機制文件合法提及檔名被誤報。全量 864 pack / 708 識別字約 0.4s。

各 verifier 另有 committed 對拍 demo(`taskpack/demo/{cocotb2,cid007-synth,cid007-lint}-demo`;
`tools/verify.sh` 的 good→PASS / bad→FAIL 閘,bad 另斷言 class = tb-fail)。

# Agent IC Design Benchmark 全量收集計畫(collect-first;CB0–CB5)

> 狀態:草案(2026-12-23)。底稿 = [agent-benchmarks.md](agent-benchmarks.md) §1、
> [agent-ic-baseline.md](agent-ic-baseline.md) §4a / §5;動線 = `.agents/skills/eda-bench-collect/`。
> 本文件只定「收集層」的順序與閘;分數面(SDL5)的重定義見 §7。

## 0. 一句話

**先把所有收得到的題目收進來(快取 → 轉錄 → committed taskpack),驗證延後、分級、可機判;
商用工具題「收但不跑」;缺的開源工具另立下載(vendor)計畫逐一補齊。**

使用者三條指令 ↔ 落地機制:

| 指令 | 落地機制 | 不讓步的閘 |
|---|---|---|
| **collect first(先收集)** | 收集(CB1)與驗證(CB4)拆成兩趟;收完的題以 `COLLECT.yaml check_status: pending` 標示 — **「已收 ≠ 已驗」必須機判可見** | 授權閘(一手 LICENSE)· 離線契約(鐵則 1)· 污染防火牆(AB5)· 體積上限(> 100 MB 切 external)|
| **skip check on missing commercial tool** | `task.yaml requires: [<tool>]` + 工具登錄表 `tools.d/`;缺工具 = SKIP(rc 3、class `tool`;verifier 與 agent 都不跑、不計分);題目照收(規格 / starter / 公開官方解)| 不呼叫商用工具、SKIP 不記成分數;`report` 分開計數 |
| **add plan for other open source tool download** | §5 vendor 表:每個缺口 = 來源 + 授權 + 體積 + 進 repo 方式 + 解鎖哪些題;走 AGENTS 動線 A(`tools/vendor.sh` → MANIFEST → builder → verify `--version` → 兩平台)| MANIFEST pin、audit「無 unit 歸屬」必紅、兩平台 green |

## 1. 現況(2026-12-23 即時盤點)

| 群 | 線 | 現況 | 下一步 |
|---|---|---|---|
| **A 已轉錄** | cvdp 268 · netlistbench 2342 · rtlbenchls 603 · veriscope 501 · verilogeval 310 · fveval 262 · adb 50 · rtllm 48 · correctbench 153 · cvdp_agentic 162 · hls-eval 15 · floorset 11 · sky130 2 = **4,727 題 / 13 線**;verifier 全在 verify 閘內(登錄表 seq 72–105)| 已過雙向自檢(cvdp_agentic 僅負控)| CB0 回填 `COLLECT.yaml`;行為零變更 |
| **B 已快取、未轉錄** | `vendor/src/pdagent-open-fixture`(532K;**缺 PIN.txt**;一手計數 basic 81 + report 11 + root_cause 21 + sta 11 = **124** 條,非論文的 343 / 353)· `iclayout-fixture`(204K,`data.parquet`)· `analoglayoutworld-fixture`(20M,tarball)| 來源在 repo,沒有轉錄器 / verifier | CB1 寫轉錄器;CB3 補工具;CB4 驗證 |
| **C 帳本有列、未三審** | EDA-env · FluxBench · Build-A-Chip · Si2 LBC | 「待查、未排」 | CB1 三審(授權 → 可機判面 → 體積)|
| **D 新候選**(2026-12-23 搜尋;**全部待一手查證,數字來自摘要**) | [ChipBench](https://arxiv.org/html/2601.21448v2)(arXiv 2601.21448;44 Verilog 生成 + 89 debug + 132 參考模型 Python / SystemC / CXXRTL)· [OpenLayout-Bench](https://arxiv.org/html/2611.18517)(arXiv 2611.18517;論文 CC BY 4.0;**以商用 EDA 工具評** → CB2 形)· [PDAgent-Bench](https://arxiv.org/html/2606.17253v7)(arXiv 2606.17253;摘要稱 90 基礎題 + 263 production;與快取 124 條的差 = 未開源面,待查)· [MMCircuitEval](https://arxiv.org/abs/2507.19525)(arXiv 2507.19525;3,614 QA 多模態 = 判卷面)· RTLLM v2.0(查 repo 的 48 / 50 是 v1 還是 v2.0)· QiMeng-ChipV-RTL(ICML 2026;是否釋出資料集待查)| 未查證 | CB1 三審 |
| **E 收不到** | CLOSER-Bench(repo 未公開)· ICLayout 私有 73 題 · CVDP held-out · 各線官方 reference | — | 不逆向、不猜題;格式自建(AB3 先例)|

## 2. 階段總表(每階段 = 一個變因 + 機判驗收 + 負控)

| 階段 | 做什麼 | 驗收(全部成立)| 負控 |
|---|---|---|---|
| **CB0 機制先行** | ① 每線 `tools/agentbench/taskpack/<bench>/COLLECT.yaml`(來源 / 授權 / 計數 / `check_status` / 分面表);② `task.yaml` 新欄位 `requires:` + `tools/agentbench/tools.d/<tool>.yaml`(`kind: open｜commercial｜judge`、`probe`、`substitute`、`unlocks`);③ `ab.py`:`platform_block` → `block()`(平台 **或** 工具),SKIP class `platform｜tool｜judge`、rc 3 不變;`report` 每線印 collected / verified / skipped-by-kind,未驗線印 `UNVERIFIED`;④ `tools/agentbench/taskpack_lint.py` 新規則 E9–E11(§3.3)| 13 線回填後 **A/B 零差**(既有 268 stub 面 + 63 agent 面);lint selftest 每條新規則一正一負 | 拔掉一個 `COLLECT.yaml` → E9 紅;`requires: [nonexistent]` → E10 紅;`done` 無證據 → E11 紅;`requires: [innovus]` 題 → sweep 必 SKIP 且 executed = 0 |
| **CB1 全量收集** | 對 §1 B / C / D 每線:授權三審 → 快取(`PIN.txt`:URL + commit + 日期 + 排除項)→ 決定性轉錄器 `tools/make_<name>_taskpack.sh`(S0 單元自檢 + 靜態 fail-closed **恆開** — 秒級、抓的是轉錄器自己的 bug,不是「驗證」)→ `tools/build.sh cmd_check_units` unit B 註冊 → `NOTICE.md` → commit,`check_status: pending` | 每線 `--check` 自不同 cwd byte-identical;`git grep '/Users/'` 乾淨;audit PASS;§1 表計數更新;每線 ≤ 100 MB(超過切 external,規則見 [external-repos.md](external-repos.md))| 動一個產出檔 → `--check` 必紅;未註冊 unit → audit 必紅 |
| **CB2 商用題「收但不跑」** | 與 CB1 同趟:官方 verifier 需商用工具的題標 `requires:`,照收規格 / starter / 公開官方解(`selftest/good` 保留給未來重定向);LLM 判卷面標 `requires: [llm-judge]` | 每線分面表計數 = 來源一手計數;SKIP 題數 = `requires` 題數;`report` 不把 SKIP 計入分母 | 偽造一題 `requires: [vcs]` 卻被執行 → 閘紅 |
| **CB3 開源工具補齊** | §5 表逐列 vendor(動線 A);每列一個 verify `--version` 閘 + 兩平台 | 每列:MANIFEST 有 pin、builder 建出、`<tool> --version` 閘綠、Linux 容器綠;選配功能驗「真的開了」(`HAVE_` + 符號 + 行為閘)| 拔 pin → audit 紅;關選配 → 行為閘紅 |
| **CB4 延後驗證** | 對 `pending` 線逐線跑動態雙向自檢(官方解 PASS / starter FAIL / 空交付 0 PASS)、兩平台、`PLATFORM_ONLY` / `DYNAMIC_REJECT` 表 + `--selftest` 新鮮度、verify 抽樣閘 + `tools/verify-gates.sh capture`、升 `check_status: done` + 證據 | 該線可升 `done`;verify 兩平台綠;**verifier 一改,舊自檢作廢**,全量重跑 | 正控不過照階梯(轉錄 → 版本 → 平台 → 組態)分類留痕,不刪題 |
| **CB5 收尾與量測面重定義** | 更新 agent-ic-baseline §4a、`docs/coverage.md` 重生、baseline-metrics §6 一列、README、self-improve-plan-v2 的 SDL5 列(268 → §7 分層)| `tools/baseline.sh local` GREEN + suite diff 零差;`tools/eda-retro.sh` 進料、`lesson-lint --max-open 0` 綠 | coverage 過期 → audit 紅 |

順序理由:**CB0 先於一切** — 沒有「已收 ≠ 已驗」的機判,collect-first 會把未驗題靜默混進分數面;
**CB1 先於 CB3** — 先知道每線到底缺什麼工具,再按下載;**CB2 與 CB1 同趟**(轉錄時就標 `requires:`);
CB4 按代價排序(§6)。**時間閘**:CB0 的共用程式變更在 SDL5 sweep 收尾前不落地(§9 第一條)。

## 3. 規約細節

### 3.1 `COLLECT.yaml`(每線一份;形狀,實際分面與計數 = CB1 轉錄時一手重數)

```yaml
bench: pdagent
source: vendor/src/pdagent-open-fixture        # repo 相對路徑;絕不寫絕對路徑
license: {data: 待查, code: 待查, ruling: ''}   # 一手 LICENSE;使用者裁決寫 ruling + NOTICE
collected: 124                                  # 轉錄產出數(與來源一手計數對照)
check_status: pending                           # pending | partial | done
check_evidence: []                              # done 必填:sweep 結果目錄 + 兩平台 run 目錄
faces:
  - {name: sta,    tasks: 11, requires: [],              status: pending}
  - {name: vendor, tasks: 0,  requires: [innovus, icc2], status: skipped(commercial)}
  - {name: qa,     tasks: 0,  requires: [llm-judge],     status: skipped(judge)}
```

### 3.2 `requires:` 與工具登錄表

```yaml
# task.yaml(新增可選欄位;省略 = 無工具需求)
requires: [nangate45]
```

```yaml
# tools/agentbench/tools.d/innovus.yaml
name: innovus
kind: commercial        # open = probe 可偵測;commercial = 離線牆內恆無;judge = 不可重現
probe: []               # open 才有:exit 0 = 有
substitute: [openroad]  # 開源替代候選;重定向 = 新 verifier、comparability: directional
unlocks: [pdagent/vendor]
```

規則:(a) SKIP 題 **不計分、agent 不跑、不花預算**;`sweep` / `report` 以 class 分開計數;
(b) `--allow-platform` 類的強制評分對 commercial / judge **不存在**(沒有工具就沒有「強制」);
(c) 重定向(§4)= 新 verifier,不是改寫商用 verifier — 口徑不同,只能 directional;
(d) 現有平台閘的兩模式自檢 SKIP / 強制語義對 platform 類不變。

### 3.3 lint 新規則(`tools/agentbench/taskpack_lint.py`;現有 E1–E8 之後)

| 規則 | 判什麼 | 負控 |
|---|---|---|
| E9 | 每個 `taskpack/<bench>/` 有 `COLLECT.yaml`,必填鍵齊,`source` 路徑存在且為相對路徑 | 刪檔 / 絕對路徑 → 紅 |
| E10 | 每題 `requires:` 的名字都在 `tools.d/`;`COLLECT.yaml` faces 的 `requires` 同 | `requires: [nonexistent]` → 紅 |
| E11 | `check_status: done` ⇒ `check_evidence` 非空且路徑存在;`pending` / `partial` 線不得被任何 verify 閘宣稱為分數面 | `done` 無證據 → 紅 |

## 4. 商用工具題的重定向表(CB2 → CB3 → CB4)

| 官方商用工具 | 題源(帳本有列者)| 開源替代(狀態)| 替代後可比性 |
|---|---|---|---|
| Innovus / ICC2 | PDAgent vendor 面(論文數 178,一手重數);OpenLayout-Bench(待查)| OpenROAD(已 vendored;ORFS 已接)| directional(PPA 口徑不同)|
| VCS / Xcelium | CVDP commercial 分集(xrun)| Icarus / Verilator + cocotb(已)| directional |
| JasperGold | FVEval PEC | SBY / mcy(已;`fveval-pec` 已是重實作)| directional(已落地)|
| Calibre | PDAgent vendor DRC 面(待查)| Magic / KLayout(已)| directional |
| Design Compiler | PDAgent synth 面(待查)| yosys(已)| directional |
| Vitis HLS | HLS-Eval QoR 面(131)| CXXRTL / XLS(本 repo HLS)| 不可比(QoR 口徑)→ 只收 exit_code 面(已收 15)|
| LLM 判卷 | VeriScope 40% · PDAgent QA · MMCircuitEval · ALW 專家 rubric | 無(不可重現 → 永不計分)| —;題目可收、`requires: [llm-judge]` |

## 5. 開源工具 / 資產補齊下載計畫(CB3)

每列走 AGENTS 動線 A:`tools/vendor.sh fetch_*`(網路機)→ `vendor/MANIFEST.txt` pin → `builder/<name>.sh`
→ `tools/build.sh` 接線 → verify `<name> --version` → 兩平台;> 100 MB 切 external repo。

| # | 工具 / 資產 | 解鎖 | 來源 · 授權(一手待查)| 體積 | 進 repo 方式 | 前置 | 序 |
|---|---|---|---|---|---|---|---|
| T1 | **Nangate45 PDK + FakeRAM collateral**(PlaceReasoner 16 題:bp_fe 30 / ethernet 30 / bp_be 46 / VeriGPU 53 MiB = 8 題;ariana×2 / swerv / vga = 8 題)| PDAgent 唯一全開源全流程面;**可比較**(官方 PPA = 論文 Tables 6/7)| ORFS platforms 子集(ORFS 已 vendored);PDAgent HF dataset 標 mixed-open-source → **逐檔查** | ≤ 160 MiB core;428 MiB external | 小的 → core 候選;大的 → external(比照 sky130)| 新建 macro-placement verifier(帳本估「多日」)| ① |
| T2 | **SystemC 參考實作 + CXXRTL**(Verilator 已有)| ChipBench 參考模型面(Python / SystemC / CXXRTL)| Accellera;Apache-2.0(待查)| 待查 | builder + `--version` 閘 | ChipBench 收錄(CB1)| ② |
| T3 | **版圖驗證接線**:Magic PEX + ext2spice → ngspice(工具全在,接線未做)| ICLayout-Bench sky130 子集 · AnalogLayoutWorld 40 題的電氣核對 | 既有 | — | verifier 工程,非下載 | 新建 layout verifier(DRC / LVS / PEX)| ② |
| T4 | **`bind` 支援的模擬器面** | FVEval design2sva 192 題(上游 TB 用 `bind`;yosys 不支援)| 先做可行性探針:Verilator / slang 的 `bind` 面(待查)| — | 可能只需版本 / variant,不需新下載 | 探針 | ③ |
| T5 | **cocotbext** | CVDP agentic +1 題 | PyPI;授權待查 | 小 | pypkgs | cocotb2 variant | ③ |
| T6 | **LibreLane** | TicTac flow 面(資料授權未決 → 仍不收);通用 flow 題 | Apache-2.0(待查)| 中 | slim → core 候選 | TicTac 授權 | ④ |
| T7 | **Icarus 12 / Yosys 0.33 pin** | VeriScope 漂移鑑別(機判面已可用 v13)| 既有來源 | 小 | variant 腳手架(比照 cocotb2-variant)| 低價值 | ④ |
| T8 | **gf180 PDK** | 第二開源 PDK | external mirror(比照 sky130)| 大 | external repo | — | ④ |

## 6. CB4 驗證順序(代價 → 收益)

① 有可比軸且全開源的線(ADB 已完;PlaceReasoner 待 T1)→ ② 純 sim 面、verifier 已有(RTL-BenchLS 類)
→ ③ 需新 verifier(版圖、macro-placement)→ ④ 僅負控線(cvdp_agentic 先例)
→ ⑤ `requires: [commercial | judge]` 面 = 永不升 `done`,停在 `skipped`。

## 7. 與 SDL5 的接口

SDL5 原列「全量 268 題」= CVDP 一線(v1 時代固定的量測面)。**2026-12-23 起 SDL5 sweep 已在跑**
(`_builds/sdl5/tasks.txt` = 268 題;runner = `tools/agentbench/agent-prep.sh` / `agent-collect.sh`;
狀態 = `tools/agentbench/sdl5-status.sh`;帳本 = `_builds/sdl5/ledger.tsv`)。本計畫完成後量測面改分層,
分數一律 **逐線**(`comparable: no` 跨線),各層 = 後續 wave:

| 層 | 線 | 性質 |
|---|---|---|
| Tier A(可比 / 等價軸)| CVDP · ADB · RTL-BenchLS · NetlistBench · CorrectBench · HLS-Eval(exit_code)· PlaceReasoner(待 T1)| 可宣稱分數 |
| Tier B(方向性)| VerilogEval · RTLLM · FVEval · FloorSet · sky130 · ChipBench(待查)| 分數僅自我對照 |
| Tier C(僅負控)| cvdp_agentic · VeriScope | 不是分數 |
| Tier S(`requires:` SKIP)| 商用 / 判卷面 | 不計分 |

SDL5 的成本裁決改以 Tier 為單位(268 題 ≈ 10⁸ token;全部 4,727 題 ≈ 2 × 10⁹)。

## 8. 待使用者裁決

| # | 事 | 選項 |
|---|---|---|
| 1 | 授權未明的線(TicTac 無 LICENSE;HLS-Eval AGPL 快照先例 = 使用者裁決照收並寫 NOTICE)| 照 HLS-Eval 先例收並寫 NOTICE / 維持不收 |
| 2 | LLM 判卷面要不要「收」 | 收(`requires: [llm-judge]`,不計分)/ 不收(現行 out-of-wall)|
| 3 | D 群新候選哪些進 CB1 | 全部三審 / 只 ChipBench + OpenLayout-Bench |
| 4 | cvdp_agentic(僅負控)回填時標 `partial` 還是 `done` | `partial`(建議:沒有正控就不是 done)|
| 5 | CB0 的共用程式變更(`ab.py block()`、lint E9–E11)何時落地 — **SDL5 sweep 進行中**(2026-12-23:`_builds/sdl5/tasks.txt` = 268 題、wave-1 已收首列 PASS;判定層一改 = 既有結果作廢)| 等 sweep 收尾再落地 / 隔離工作樹開發、收案後合併(建議)|

## 9. 風險

- **量測進行中改判定層** → SDL5 sweep 跑的期間,`ab.py` / verifier / lint 的變更**不落地**
  (skill 規則:判定層一改 = 先前結果作廢);CB0 共用程式部分隔離工作樹開發、收案後合併(§8 第 5 項)。
  CB1 只增新的 `taskpack/<bench>/` 目錄,但新 pack 的私有識別字可能讓 `ab.py check`(AB5 閘)轉紅 → 整合前先跑一次。
- **未驗題混進分數面** → CB0 的 E11 + `report` UNVERIFIED + coverage.md 標示三道防線;CB0 沒落地前不開 CB1。
- **「collect first」被讀成「授權也先收」** → 授權閘不讓步(§0);裁決留痕。
- **verifier 一改舊自檢作廢**(skill 規則)→ CB4 任何 verifier 變更後全量重跑兩平台。
- **體積** → 每線 ≤ 100 MB;T1 大設計走 external;`vendor/src/*-fixture` 全部補 `PIN.txt`(pdagent-open 現缺)。
- **共用程式變更**(`ab.py block()`、lint)→ 主 session 自己做,不派子代理(eda-dispatch §一)。

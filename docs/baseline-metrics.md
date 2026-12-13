# 五構面 Baseline 彙總帳本(自我改進迴圈度量頁)

> 2026-12-14 初建(Iter 0 基線快照)。上位計畫:[self-improve-plan-v1.md](self-improve-plan-v1.md) §4b / §5。
>
> **單一真相源分工(不重複抄錄明細、不生文件碎片)**:
> - 原始明細續留既有權威檔:`docs/regression-baseline-<os>-<arch>.md`(regression 66 suite,由 `tools/regression.sh` 自動重產)、`docs/agentbench-cvdp-baseline.md`(CVDP 209 題逐題表與 class 分布)、`docs/pitfalls.md`(坑索引)。
> - 本檔只存**五構面跨迭代聚合對照(baseline → 迭代新值)**與 SL4 A/B diff 摘要;每次迭代 commit 隨附本檔 diff 作為機判證明。未有實測現值者一律標「**待測**」並附量測指令/量測點,絕不猜填。

## 0. 五構面總覽(Iter 0 基線 vs 最新迭代)

| 構面 | 核心機判指標 | Iter 0 基線現值 | 最新迭代 | 改進 / 退化判準 |
|---|---|---|---|---|
| **① 建置更快** | `tools/build.sh` 冷/暖 wall time(s)+ 逐組件耗時 | 冷/暖全量 **待測**(ccache 暖迭代槓桿已證 23×:`yosys` 229s→10s,全測判準不開) | — *(尚無後續迭代)* | 冷建或暖迭代 wall 降且三件套全綠 = 改進;無故變慢 = 退化調查 |
| **② 品質更穩** | verify 閘數(0-FAIL/0-SKIP)、兩平台 regression 0-FAIL、兩次 run 零差 | darwin verify **89/0/0**(兩輪)、reg **64/0/2**;linux(A6)verify **77/0/0**、reg **66/0/0**(89-gate 樹待測);CVDP **209/209 零差** | — | 閘數單調不減、兩平台 0-FAIL、兩次 run 零差;任一 PASS→FAIL = 迴歸 |
| **③ 錯誤更少** | `result.json` §2 5 桶 `class` 分布(`harness-error` 優先歸零)+ `pitfalls.md` 迭代新增/復發數 | `class` 分布 **待測**(SL0 未落地;現僅 gate 粗分:validity 142 / tb 66 / timeout 1);pitfalls 累計 **129 列**(harness/klayout 節 8 列) | — | `harness-error` 單調降至 0(`>0` 禁宣稱能力分數);舊坑復發 = 退化(目標 0) |
| **④ 流程更順** | SL1 chaos 閘覆蓋數(0→4)+ 孤兒進程/長跑打斷事故數/迭代 | chaos 閘 **0/4**(既有 verify 另含 3 筆拒收對拍);F3 孤兒歷史 1 次 → 第一圈實證 `gcd_0023 × 8s` **0 殘留**;事故計數自 SL0 起記 | — | chaos 閘 4/4 進 verify;F3 類孤兒與長跑打斷復發率 = **0** |
| **⑤ Agent 解題** | AB2(209/解鎖後)+ AB3(1)+ AB4(2)之 PASS 數(stub 下限 → agent 分數)+ 失敗 class 分布 | stub:AB2 **0/209**(零差)、AB3 **0/1** *(正式 run 待測)*、AB4 **0/2** *(正式 run 待測)*;正向控制:CVDP 3 PASS、AB3 3/3、AB4 mux 5/5 & ahuja 8/8;agent **待測**(SL5) | — | `harness-error = 0` 且兩次 run 零差前提下,PASS 數高於 stub 基線且逐迭代上升 |

---

## 1. 構面 ①:Toolchain Build Faster(建置更快)

> 規則:全量離線驗收判準(`tools/baseline.sh` / `tools/test-linux-docker.sh`)**一律不開 ccache**;ccache 只作開發暖迭代加速槓桿,冷/暖指標分欄記錄、不得混比。
> 量測缺口:`builder/common.sh:52-87` 的 `run_component` 目前僅印 `[build] <name>` 與 `<name> 完成`,**尚未記錄逐組件秒數**;補齊該量測點後即可自動產出每組件耗時表。

| 迭代 / git | 平台 / 硬體 / NPROC | 全量冷建 wall(s) | 暖迭代單組件參考 wall(s) | Top 慢組件(耗時) | 備註 / 驗證 |
|---|---|---|---|---|---|
| Iter 0(基線快照) | darwin-arm64(native) | **待測** *(量測:`rm -rf _builds _libs output/stage && time tools/build.sh`)* | **待測** | **待測** *(待 `run_component` 補逐組件秒數)* | 現有 `docs/regression-baseline-darwin-arm64.md` 1666s 為 regression 耗時,非 build 耗時 |
| Iter 0(基線快照) | linux-arm64(docker 斷網) | **待測** *(量測:`tools/test-linux-docker.sh` 並記錄 `tools/build.sh` 起訖)* | **待測** | **待測** | — |
| *(已證明加速槓桿 — 非全測基線)* | linux docker volume 樹(開 ccache) | — | `yosys` **229s → 10s**(23×,命中率 95–97%) | — | 任務書前期實測事實;全測判準不開 ccache,僅證暖迭代提速可行性 |

---

## 2. 構面 ②:Quality More Stable(品質更穩)

| 迭代 / git | 平台 | verify(pass/fail/skip) | regression(PASS/FAIL/SKIP,總耗時) | audit-offline | benchmark 兩次 run 零差 | 原始出處 |
|---|---|---|---|---|---|---|
| Iter 0(`7d94963bb`–`eebd442f6`) | darwin-arm64 | **89 / 0 / 0**(兩輪實測綠,含 klayout CLI) | **64 / 0 / 2**(1666s @ `7d94963bb`) | **PASS** | CVDP **209/209 零差**;AB3/AB4 **待測** | `docs/agent-ic-baseline.md:54-55`、`docs/regression-baseline-darwin-arm64.md`、`docs/agentbench-cvdp-baseline.md:7-8` |
| Iter 0(`0f27cf090`,A6 樹) | linux-arm64(docker 斷網) | **77 / 0 / 0** *(現行 89-gate 樹 **待測**)* | **66 / 0 / 0**(2667s @ `0f27cf090`) | **PASS** | **待測**(下輪 `tools/baseline.sh linux`) | `docs/agent-ic-baseline.md:56-57`、`docs/regression-baseline-linux-arm64.md` |

---

## 3. 構面 ③:Less Error(錯誤更少)

### 3.1 失敗分類學 5 桶分布(CVDP 209 題;SL0 落地後啟用)

> `tools/agentbench/ab.py:120-121,157-166` 目前尚未輸出 `metrics[].class` 欄位(SL0 未落地)。下表 Iter 0 先記現有 `docs/agentbench-cvdp-baseline.md` 的 `gate` 粗分(無法區分 `tb-FAIL` 內是否混有 `compile-error` 或 `harness-error`),SL0 落地後重判入帳。

| 迭代 / git | agent / 題數 | `validity` | `compile-error` | `tb-fail` | `timeout` | `harness-error` | 備註 / 出處 |
|---|---|---|---|---|---|---|---|
| Iter 0(`25c19ba70`) | `stub-copy`(209) | **待測** *(gate 粗分:142)* | **待測** *(混於 tb-FAIL 66)* | **待測** *(混於 tb-FAIL 66)* | **待測** *(gate 粗分:1 = `gcd_0023`)* | **待測** *(SL0 落地後首算)* | `docs/agentbench-cvdp-baseline.md:27-241` |

### 3.2 `docs/pitfalls.md` 坑數流量與舊坑復發追蹤

> 區分原則:**新坑新增列數** = 邊界擴張的正常發現流量;**舊坑復發次數** = 已被記錄卻再次踩中(退化警報,目標 = **0**)。

| 迭代 / 日期 | pitfalls 累計列數 | 本迭代新增列數 | harness/klayout 節列數 | 舊坑復發次數 | 備註 / 出處 |
|---|---|---|---|---|---|
| Iter 0(2026-12-14 快照) | **129** | *(基線盤點,未按迭代拆)* | **8**(含兩輪 agentbench 新增:SIGPIPE 殺監管者、BSD grep `\s`、變數錯位、孤兒收屍等) | **待測** *(自 SL0 起逐迭代計)* | `docs/pitfalls.md`(全檔表列 + 第 203–216 行) |

---

## 4. 構面 ④:Workflows Less Problem(流程問題更少)

| 迭代 / 日期 | SL1 chaos 閘覆蓋數 | 孤兒進程事件(F3 類) | 長跑打斷 / 未落盤事故數 | 實證與出處 |
|---|---|---|---|---|
| 歷史實害(2026-12-13,修前) | 0/4 | **1 次**(`gcd_0023` 孤兒 vvp 燒 3h) | 已記案(背景 job 打斷 baseline、平行 session 清 untracked 檔 ×2、長跑中編輯腳本) | `docs/pitfalls.md:188,207,215`、`docs/self-improve-plan-v1.md:40,43`、`AGENTS.md:67` |
| Iter 0 / 第一圈實證(2026-12-14,`87544b0eb`) | **0/4** *(註:既有 verify 89 閘另含 3 筆拒收對拍 — selftest 無產物、orfs 白名單、ngspice starter)* | **0 殘留**(實證:`gcd_0023 × 8s` 預算 → `killpg` 終止行程群組 + 零殘留 vvp) | **待測** *(自 SL0 起每迭代歸零追蹤)* | `tools/agentbench/ab.py:28-39,105-119,198-212`、`docs/self-improve-plan-v1.md:52-63`、`tools/verify.sh:499-583` |

---

## 5. 構面 ⑤:Agent Solve Problem Improve(Agent 解題能力提升)

> 門禁:`harness-error > 0` 或未達兩次 run 零差者,不得宣稱能力分數。正向控制僅證明題目與 verifier 可解,不計入 agent 分數。

| Benchmark 線 | 題數 | stub 基線 PASS(下限) | 正向控制(可解性上限) | Agent PASS(SL5 起) | 失敗 `class` 分布 | 出處 / 量測指令 |
|---|---|---|---|---|---|---|
| **AB2 CVDP** | 209 *(SL3 目標 ~270)* | **0 / 209**(兩次 run 209/209 零差) | 3 題手解/手寫 PASS(`8x3_priority_encoder_0001`、`16qam_mapper_0001`、`Carry_Lookahead_Adder_0005` = CLA_0005)+ 1 錯解 FAIL(`scrambler_0001`) | **待測**(SL5) | **待測**(SL0→SL5) | `docs/agentbench-cvdp-baseline.md`;量測:`agentbench.sh run` 全集 ×2 |
| **AB3 sky130**(`gcd-floorplan`) | 1 | **0 / 1** *(bad 白名單拒收已進 verify;正式 stub 兩次 run **待測**)* | good 解 **CLOSE 3/3**(全流程 + DRC 0 + WNS≥0) | **待測**(SL5) | **待測**(SL0→SL5) | `docs/agent-ic-baseline.md:64`、`tools/verify.sh:541-557` |
| **AB4 ADB**(`mux` + `ahuja`) | 2 | **0 / 2** *(starter 拒收已進 verify;兩題完整 stub 兩次 run **待測**)* | 官方公開解:`mux` **5/5**、`ahuja` **8/8** | **待測**(SL5) | **待測**(SL0→SL5) | `docs/agent-ic-baseline.md:54,65`、`tools/verify.sh:560-583` |

---

## 6. 迭代日誌與 SL4 A/B Diff 紀錄

> 每完成一輪(SL0–SL5 或專項優化)在此追加一列,寫明單一變因、影響構面(①–⑤)與機判 diff 證據。

| 輪次 / 日期 | git | 單一變因 | 對應構面 | 機判 diff 證據(baseline → 新值) |
|---|---|---|---|---|
| 第一圈實證(2026-12-14) | `87544b0eb` | `ab.py` `Popen(start_new_session)` + `killpg(SIGKILL)` 收屍(F3 修復) | ②④ | 孤兒殘留:歷史 3h 孤兒 vvp → `gcd_0023 × 8s` 預算 **0 殘留**;darwin verify **89/0/0** 全綠(`docs/self-improve-plan-v1.md` §1.2b) |
| Iter 0 基線收口(2026-12-14) | `eebd442f6`+ | 建立五構面 baseline 彙總帳本與 §4b 對照表(未動工具鏈/harness 程式碼) | ①–⑤ | 盤點五構面現值與「待測」量測點,作為 SL0–SL5 迭代比對起點 |

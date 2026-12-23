# 自我改進迴圈計畫 v2(SDL — Self-Develop Loop)

> 2026-12-22 初稿;同日裁決通過(D1–D8 全數照建議,§8)並開始執行 — 進度見 §4 各階段 ✅ 標記。
> 定位:v1([self-improve-plan-v1.md](self-improve-plan-v1.md))把「benchmark 當測量儀」的迴圈
> 跑通了 SL0–SL5,受益者主要是**測量系統本身**;2026-12-21 的 10x 提案
> (`_builds/proposals/eda-knowledge-harden-10x.html`)又證明「教訓只在文字裡 = 1.2x,
> 可執行閘 + 協定 = 10x」,但它的 **D 節(教訓進料迴圈)沒有落地**。v2 要補的就是這一塊:
> 讓**每一個 session 的失效**自動變成「閘 / skill 規則 / 登記的債」三選一,
> 並用同一套**三層驗證階梯(proven → smoke → regression)**守護整條 IC 設計工具鏈的
> 結構優化與 skill 發展。上位文件不變:[agent-benchmarks.md](agent-benchmarks.md) §4.3、
> [agent-ic-baseline.md](agent-ic-baseline.md)、[baseline-metrics.md](baseline-metrics.md)、
> [handoff.md](handoff.md)。

## 0. 心智模型(一句話)

> **session = 燃料,分類 = 羅盤,三層階梯 = 守門;一條教訓若沒有變成可執行的閘或帶觸發時機的
> skill 規則,就只是一筆「登記的債」— 債的數量要被量測,舊坑復發必須是 0。**

v1 的閉環是「量測 → 分類 → 修 → 回歸 → 重測」,對象是 harness 與 agent 分數;v2 把同一個閉環
往兩端延伸:**前端加「進料」**(把 session 失效收進機讀帳本),**後端加「三層階梯」**
(把散落的正控 / 負控 / selftest 統一成一個名為 `proven` 的快速層,再接既有 smoke /
regression),對象擴到**整條工具鏈的結構**與 **skill 本身**。

## 1. 歷史量到的缺口(v2 的燃料;全部可機判覆核)

| # | 量到的缺口 | 證據(2026-12-22 盤點) | 迴圈缺口 → §4 |
|---|---|---|---|
| G1 | **知識八成停在文字** | `docs/pitfalls.md` ~258 列資料列,只有 **49 列**提到閘 / 工具(19%),`verified-on` 標記只有 **2** 處 | SDL0:每列必附「閘名或債」+ verified-on |
| G2 | **沒有機讀的教訓帳本** | `docs/`、`tools/` 皆無 lesson / retro 檔;復盤只靠 `eda-long-run-protocol` 的「收尾 5 分鐘」人肉規則;10x 提案 D 節未建 | SDL0:`docs/lessons.tsv` + `tools/eda-retro.sh` |
| G3 | **舊坑會復發** | baseline-metrics §3.2:「長跑中編輯腳本」同根因復發 **3 次**(12-16 / 12-17 ×2,累計 3);協定 skill 剛寫完的 12-21 又自踩規則 12 ×2、規則 8 多次(handoff F15 / F16)| SDL0 復發偵測 + SDL1 把「正在跑不得編輯」變成閘 |
| G4 | **proven 層沒有統一入口** | 正控 / 負控散在各 pack 產生器的 `--selftest` / `--check`、`verify.sh` 的 demo good/bad 閘、`ab.py selftest`(18 斷言)、`dispatch.ts selftest`、`plan-tests.sh --selftest`、`taskpack-lint` E1–E8;要證明「儀器能量」得手拼一輪 | SDL1:`tools/baseline.sh proven` |
| G5 | **smoke 是 1438 行單體** | `tools/verify.sh` 130 閘全在一檔;`plan-tests.sh` 能選 BUILD / SUITES,卻**不能選 smoke 子集**;閘數漂移(AGENTS 寫 128、驗收寫 130,handoff §7 #4)| SDL2:閘登錄表 + 計數自動衍生 |
| G6 | **工具鏈 ↔ 閘 ↔ 題 ↔ skill 無可追溯矩陣** | 14 pack(~4.7k task.yaml)、15 verifier、66 suite、60 列 `components.tsv` 之間沒有一張「哪一段被誰證明」的表 | SDL2:`docs/coverage.md` 自動生成 |
| G7 | **skill 全是協定類、無領域類、無 lint** | 5 支 skill 共 37 條規則,只有 `eda-long-run-protocol`(12 條 / 9 個日期事故)與 `eda-linux-docker` 遵守「每條規則引用一次真實事故」;**沒有任何 skill 被「觸發過並驗證」的測試**;`tests/` 有 17 個領域目錄卻沒有對應 skill | SDL2 skill-lint;SDL3 領域 skill |
| G8 | **結構優化(①建置)有基線無變因** | 暖重跑只省 **14%**(baseline-metrics §1):builder 無「已完成即跳過」閘;逐組件計時點已在(`run_component (Ns)`)但沒有跳過機制消費它 | SDL4:skip 閘 |
| G9 | **跨 harness 的歷史不在 repo 裡** | OpenViking 伺服器不可達(`127.0.0.1:1933` 連線拒絕);本計畫的歷史只能取自 repo 文件(F1–F26、handoff F1–F16、pitfalls)| §8 D7:修復,但迴圈**不得依賴**它 |
| G10 | **工作樹 332 檔未 commit** | handoff §2 / §7 #1:上輪全部變更(310 為 VerilogEval expect 修正)未入 git;任何結構重構疊在髒樹上都無法乾淨 A/B | §8 D6:先 commit |

> 結論沿用 v1 §1.3 並推進一步:v1 說「失效沒有一件是 EDA 工具能力問題」;加上 12-21 的
> 「reasoning 已是 high,失誤照樣發生」— 瓶頸既不是工具也不是推理深度,是**知識的形態**。

## 2. 三層驗證階梯(proven / smoke / regression)

| 層 | 回答的問題 | 內容 | 現況 | 目標形態 |
|---|---|---|---|---|
| **L1 proven** | 儀器本身量得到嗎?| 全部正控(官方解 / good → PASS)、負控(starter / stub / bad → FAIL)、每支閘的**負控必紅**(SKIP 不算過)、全部 selftest(`ab.py` 18 斷言、`dispatch`、`plan-tests`、`taskpack-lint` E1–E8、產生器 `--check`)| 散落 6 處,手拼 | `tools/baseline.sh proven`:一個指令、輸出寫檔、rc 判定、分鐘級 |
| **L2 smoke** | 工具鏈端到端健康嗎?| `tools/verify.sh` 130 閘(兩平台 0 FAIL / 0 SKIP)| ✅ 存在,單體 | 閘登錄表;`plan-tests.sh` 可選子集;計數自動衍生 |
| **L3 regression** | 跟 baseline 比有沒有變?| `tools/regression.sh` 66 suite(0 FAIL)+ `ab.py sweep`/`diff`(逐題零差)+ `audit-offline.sh`;兩平台 | ✅ 存在 | 不動;只把「regression 與 doc 搬回同輪」寫進驅動(協定規則 11)|

階梯規則(與 v1 §3「沒有 diff 與 gate 的改動一律不算數」同一血統):

1. **由快到慢、上層紅就不跑下層**:proven 紅 = 儀器壞了,此時 smoke / regression 的數字不可信。
2. **verifier / 判定層 / 任何閘一改,該層以下全部重跑**(沿 `eda-dispatch` §七:「先前的自檢結果作廢」)。
3. **新閘必附負控**(repo 既有鐵則);負控必須「被實際觸發過」(`dispatch.ts selftest` 的原則)。
4. proven 層的「全量」與「抽樣」分開標:每次迭代跑抽樣(分鐘級),每個 phase 收尾跑全量。

## 3. 統一進料:失效 → 落點(把三套分類學併成一張表)

現有三套分類:ab.py 五桶(validity / compile-error / tb-fail / timeout / harness-error)、
`eda-long-run-protocol` 的 K/P/T/D、v1 §1.2 的 F1–F26。v2 不新增分類,只統一**落點規則**:

| 類 | 症狀 | 誰的責任 | 落點(三選一,不得「用記的」)| 既有實證 |
|---|---|---|---|---|
| **H** harness / 儀器 | `harness-error` > 0、假綠燈、閘沒被觸發過 | 我們 | `tools/` 閘 + 負控 | F3 孤兒 → `killpg` + chaos 閘;bsdtar 假綠 → 消費端驗 |
| **K** 知識 | 已知坑再踩、單平台假設 | 我們 | builder 修法 + pitfall(**附閘名 + verified-on**)| slang multiarch;AppleDouble |
| **P** 協定 | 狀態遺失、重複啟動、繞過正規入口 | 我們 | `tools/eda-run.sh` / `eda-resume.sh` + **skill 規則(附觸發時機)** | F5 21 小時沒人發現 → resume 協定 |
| **T** 工具保真 | 引號炸、JSON 工具呼叫格式錯 | 模型 × 平台 | skill 規則(規則 8)+ 腳本檔慣例 | F3/F16 巢狀 `bash -c` |
| **D** 紀律 | 輸出未限流、沒驗證就宣稱 | 模型 | skill 規則 + 可機判者升閘 | F7 150 行 diff |
| **A** agent 能力 | 真題失敗(tb-fail / compile-error)| 題目面 | 不進本迴圈的進料;歸 SL5(v1)繼續 | F12–F17 |

落點為「債」的條件:需要動共用程式但當輪不動、需要使用者裁決、或需要跨 phase 的重構。
債不是失敗,**沒登記的債才是**。

## 4. 迭代計畫(SDL0–SDL5;每階段 = 一個變因 + 機判驗收 + 走完三層)

| 階段 | 做什麼 | 驗收(全部成立)| 構面 |
|---|---|---|---|
| **SDL0 進料帳本** ✅(2026-12-22;`tools/lesson-lint.sh` E1–E14 + selftest 11/11、`tools/eda-retro.sh`、`docs/lessons.tsv` 48 列、audit +1 PASS 含負控) | ① `docs/lessons.tsv`(欄:`id date symptom root_cause class H/K/P/T/D/A landing gate_or_skill status open/gated/skill/debt verified_on evidence`);② `tools/eda-retro.sh`:讀 `_builds/ledger.tsv` + 自上次的 git log + handoff 復盤段 → 產生草稿列(人只補 class / landing);③ `tools/lesson-lint.sh`:每列 landing 必為 gate / skill / debt 之一、`gated` 必指向存在的工具 / 閘、pitfalls 新列必附閘名或 debt、`verified_on` 必填;④ 回填:把 v1 F1–F26 + handoff F1–F16 逐筆登記(範本 = 兩份既有表的「根因分類 → 迴圈缺口」欄,幾乎是現成欄位)| lessons.tsv ≥ 40 列且 lint 綠;**負控**:放一列 landing 空白 → lint 必紅;G1 數字可即時重算(有閘的 pitfalls 列 ≥ 49 → 只增不減)| ③④ |
| **SDL1 proven 層** ✅(2026-12-22;`tools/proven.sh` + `baseline.sh proven` / `local [0/3]` + 容器 `PHASES=proven`;兩平台 31 checks / 0 unexpected / 1m46s;負控 good→bad 必紅、L1 紅 → `local` exit 4) | `tools/baseline.sh proven [--full|--sample N]`:依序跑全部 selftest → 每支可負控的閘各放一個壞例 → 抽樣正控(每 pack good 必 PASS、starter 必 FAIL;`--full` 跑全 14 pack);輸出 `_builds/proven-<ts>.tsv` + 總 rc。**不新寫閘,只接線既有的**;缺的負控清單直接登記為 SDL2 的債 | 兩平台 proven 綠;`--sample` ≤ 10 分鐘;**負控**:暫時把一支 demo good 解換成 starter → proven 必紅;證明「上層紅就不跑下層」(proven 紅時 `baseline.sh local` 拒跑,exit 4)| ②③④ |
| **SDL2 結構 I:登錄與可追溯** ✅(2026-12-22;`tools/verify-gates.sh` 動態捕獲 + 兩平台零差 130/130 + verify 尾端漂移斷言實證攔截;`plan-tests.sh` SMOKE=;`docs/coverage.md` 生成 + audit 新鮮度;`tools/skill-lint.sh` S1–S4 + 既有 skill 28 條規則補引證;L0053 negctl 盤點 = 債) | ① `tools/verify-gates.tsv`(`id area comps cmd_src tier`),先以**零行為變更**方式從現有 `run` / `guard` 呼叫機械產出,`verify.sh` 的計數改由登錄表衍生(128 vs 130 漂移消失);② `plan-tests.sh` 新增 `SMOKE=<ids>` 輸出(改 builder → 只跑該組件的 smoke 子集);③ `docs/coverage.md` 自動生成:工具鏈段(HLS→RTL→sim→formal→synth→P&R→GDS→DRC/LVS→類比→軟體)× verify 閘 × regression suite × taskpack × skill;④ `tools/skill-lint.sh`:SKILL.md 每條規則必引用一次日期事故、引用的工具 / 路徑 / 閘必存在、front-matter 必含「觸發時機」;⑤ 把 SDL1 列出的缺負控閘逐一補負控 | 登錄表與 `verify.sh` 實跑計數**零差**(130/130,兩平台);`SMOKE=` 子集在改單一組件時 < 3 分鐘;coverage.md 無空白格(空格 = 登記為債);skill-lint 對 5 支既有 skill 跑過並列出不合規則(預期 eda-bench-collect / eda-dispatch 補日期);**負控**:拔掉登錄表一列 → verify 計數必少 1 且 report 必報 | ①②④ |
| **SDL3 skill 發展** ✅(2026-12-23;9 支 skill 全綠:新增 `eda-lesson-intake`、`eda-skill-authoring`、`eda-rtl2gds`(8 條,子代理)、`eda-sim-tb`(8 條,子代理);每支正控 + 負控實跑並由主 session 重驗;skill-lint selftest 7 / 7) | 兩類並行,走 `eda-dispatch`(skill 目錄天然隔離,`allow` 前綴 = `.agents/skills/<name>/`):**(a) 迴圈 skill** `eda-lesson-intake`(收尾復盤 → lessons.tsv → 分流;= 10x 提案 D 節)+ `eda-skill-authoring`(本表 SDL2 ④ 的規則 + 範本);**(b) 領域 skill**,每支由 `tests/<area>/` + 對應 regression suite + pitfalls 該節**蒸餾**而來,每條規則引用 fixture 路徑與閘:`eda-rtl2gds`(tests/orfs + e2e/orfs-*;DRC / WNS 判讀)、`eda-sim-tb`(tests/cocotb、serv;timescale / `COCOTB_RESOLVE_X` / iverilog VPI env)、`eda-analog`(tests/ngspice + ADB;deck 與 PVT)、`eda-formal`(tests/formal、mcy)、`eda-fpga`(tests/ecp5、pnr)、`eda-hls`(tests/xls)、`eda-add-component`(AGENTS 動線 A + patches/README)| 每支 skill:skill-lint 綠、規則 ≥ 5 且每條有日期事故或 fixture、**正控** = 以該 skill 的動線對一個已知 good fixture 做一次 → 閘綠、**負控** = 故意違反一條規則 → 對應閘必紅;主 session 收案重驗(子代理回報不是結論)| ④⑤ |
| **SDL4 結構 II:建置** ✅(2026-12-23;`component_fingerprint` + skip marker;暖全量 1820s → **5s**;冷 2233s = +5.3%;負控 ×3 + Linux 容器建→skip;`tools/cold-build.sh`) | builder「已完成即跳過」閘:stage 記 `(component, builder 腳本 hash, sources hash, deps hash)` marker,全部相同即跳過;`--force` 重編。**單一變因**,不碰 ccache 判準 | 暖重跑 wall 由 1820 s(−14%)顯著下降且**三件套全綠**;冷建 wall 不退化(±5%);`--check` 對 marker 過期必報(負控:改一行 builder → 必重編);兩平台 | ①② |
| **SDL5 agent 面(沿 v1 SL5-c)** | 全量 268 題 agent run(成本 = 億級 token;前置 = SDL1 proven 讓每輪收案重驗從「全量 verify」降為「proven 抽樣」)| 沿 v1 §4 SL5 驗收(`harness-error = 0`、兩次量測零差、逐題 class 入帳)| ⑤ |

### 4.1 為什麼是這個順序

- **SDL0 先於一切**:沒有進料,迴圈靠人記;v1 / 10x 兩份計畫都死在「教訓停留在文字」。
- **SDL1 先於任何重構**:之後每個 phase 都要證明「我沒弄壞儀器」,proven 抽樣把這件事從
  「全量 verify + regression(30 分+)」壓到分鐘級,重構才有可負擔的迴圈。
- **SDL2 先於 SDL3**:skill-lint 與 coverage 矩陣是 skill 的驗收儀器;先有尺再做衣服。
- **SDL4 最後**:它是唯一會動 `tools/build.sh` 行為的變因,放到三層階梯與登錄表都穩了之後。
- 共用程式(`ab.py` / `verify.sh` / `audit-offline.sh` / `dispatch.ts`)的改動**不派**,
  主 session 自己做(`eda-dispatch` §一);SDL3 的 skill 目錄可派。

### 4.2 構面覆蓋矩陣

| 構面 | SDL0 | SDL1 | SDL2 | SDL3 | SDL4 | SDL5 |
|---|---|---|---|---|---|---|
| ① 建置更快 | — | — | smoke 子集省迭代時間 | — | **skip 閘** | — |
| ② 品質更穩 | — | **proven 統一入口** | 登錄表零差 + 計數自動 | skill 正控 | 三件套 | — |
| ③ 錯誤更少 | **帳本 + lint** | 缺負控清單 | 補負控 | 領域知識可執行 | — | — |
| ④ 流程更順 | **復發偵測** | 上層紅不跑下層 | 可追溯 | 迴圈 skill | — | — |
| ⑤ Agent 解題 | A 類分流到 SL5 | 收案重驗提速 | — | — | — | **全量 268** |

## 5. 每一輪的標準動線(固定)

```
tools/eda-resume.sh                         # 0 唯讀;exit 3 → 只追蹤
tools/eda-retro.sh --since <上次>            # 1 進料草稿 → 補 class / landing → lesson-lint
                                            # 2 挑「我們的責任」最大桶(H > P > K > T > D),一個變因
                                            # 3 修:閘(+負控)/ skill 規則(+觸發時機)/ builder
tools/baseline.sh proven --sample           # 4 L1 紅 → 停,不跑下層
SMOKE=<area> tools/verify.sh                # 5 L2 子集(迭代中);phase 收尾跑全量
tools/baseline.sh local / linux             # 6 L3 兩平台(長跑 → eda-run.sh + tmux)
                                            # 7 入帳:lessons.tsv status 翻轉、pitfalls 列附閘名 + verified-on、
                                            #    baseline-metrics 五構面 diff、coverage.md 重生
```

驗收線:**舊坑復發 = 0**(lessons.tsv 裡 `class=K` 且同一 root_cause 再出現 = 迴圈退化,
優先於任何分數)。

## 6. 與現有驗收的接線(不新增平行體系)

- L2 / L3 **就是**既有 `verify.sh` / `regression.sh` / `audit-offline.sh` / `ab.py sweep`+`diff`;
  v2 只新增 L1 的入口與 L2 的登錄表,三件套的判準文字不改。
- 五構面帳本仍只在 [baseline-metrics.md](baseline-metrics.md);v2 新增的機判指標只有兩個,
  都進 §3 / §4:**「有閘的 pitfalls 列占比」**(G1)與**「未登記的債 = 0」**。
- 進料帳本 `docs/lessons.tsv` 是 v1 §1.2 失效表與 handoff §4 復盤表的機讀版;那兩張表保留
  給人讀,帳本給 lint 讀,欄位一一對應(症狀 → 根因分類 → 迴圈缺口 = symptom → class → landing)。
- 領域 skill 與 `tests/` 的分工:fixture 是真相,skill 是動線;skill 不得複製 fixture 內容,
  只引用路徑 + 判準。
- 收案規矩沿 `eda-dispatch` §四;長跑沿 `eda-long-run-protocol`。

## 7. 非目標(本計畫外)

LLM 評審題、Xcelium 面、heavy agentic 集(v1 非目標沿用);權重訓練(10x 提案 D6:教訓帳本
> 100 列乾淨資料前不考慮);verify.sh 的**語意**重構(只做登錄與計數衍生,行為零變更);
ccache 判準(全測不開,沿既有規則)。

## 8. 前置與待裁決

| # | 事項 | 建議 |
|---|---|---|
| D6 | **先 commit 工作樹 332 檔**(handoff §7 #1)— 髒樹上做 SDL2 的 A/B 無法歸責 | 拆兩筆(VerilogEval expect 修正 / 長跑協定 + Linux 修法),orfs-tune in-flight 由你定 |
| D7 | OpenViking 不可達(G9)— 跨 harness 的 session 歷史取不到 | 用 `ov-memory-doctor` 修;但 SDL0 的歷史來源以 repo 文件為主,修好後只當補充 |
| D1 | 依 SDL0 → SDL1 → SDL2 → SDL3 → SDL4 → SDL5 順序逐階段做,每階段收尾報告 | 是 |
| D2 | proven 層入口:`tools/baseline.sh proven` 子指令 vs 獨立 `tools/proven.sh` | 子指令(單一入口,與 local / linux / report 並列)|
| D3 | `docs/lessons.tsv` 進 git vs 留 `_builds/` | 進 git(它是 audit 對象:landing 指向的工具必須存在)|
| D4 | 領域 skill 首批 | `eda-rtl2gds` + `eda-sim-tb`(事故與 fixture 最多:ORFS / cocotb 兩節 pitfalls、e2e suites)|
| D5 | verify 登錄表的做法 | 先「零行為變更」機械產出 + 計數衍生,再做 `SMOKE=` 子集;**不**先重構 1438 行 |
| D8 | SDL0 回填範圍:只回填 v1 F1–F26 + handoff F1–F16(≥ 40 列)vs 連 pitfalls ~258 列全回填 | 先前者;pitfalls 逐列補閘名由 lesson-lint 的「只增不減」規則漸進逼迫 |

> **2026-12-22 裁決:D1–D8 全數照建議通過。** 執行細節的兩個調整:(a) landing 值 `gate` 定名為
> `tool`(tools/ builder/ 的閘或修法皆算可執行落點;lint E13 的「復發必升級」仍認 tool);
> (b) orfs-tune in-flight 以獨立 WIP commit 入 git(可單筆 revert),不混入本輪兩筆。
>
> **2026-12-23 債清理(使用者指示「fix it」)**:L0053(逐閘負控盤點 → `verify-gates.sh negctl`,self 31 / absent 8 / — 92,真債 6 閘列 coverage.md)、
> L0021(AB5 結構性誤報 → `ab.py check` 分內容詞 / 結構詞,--strict 保留舊行為,合成 pack 負控)、L0061(負控壞例沒建出來 →
> `tools/skip-marker-selftest.sh` 每步先斷言契例 / 壞例存在,10 / 10)、L0063(暖跑其實是冷建 → `build.sh` 冷建守衛,非 eda-run / ALLOW_COLD /
> 容器 PHASES 一律拒)。SDL5 = 使用者 2026-12-23 裁決「just do it」→ 執行中。

(End of file — 117 lines)

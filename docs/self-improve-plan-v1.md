# 自我改進迴圈計畫 v1(self-improve loop)— 自我反思 + 迭代計畫

> 2026-12-14 初稿。定位:把 2026-12-13/14 全線落地後的**自我反思**(什麼有效 /
> 什麼失效、附實測證據)收斂成一份**可機判的迭代計畫** — 用我們已建成的
> benchmark 面(CVDP 209 題零差基線、AB3 後端題、AB4 類比題)+ 驗收三件套
> (verify 89 / regression / audit)當「測量儀」,讓 harness 與工具鏈的每一次
> 改動都走完「**量測 → 失敗分類 → 修 → 回歸 → 分數回升**」的閉環
> (= agent-benchmarks.md §5 的 AB5 A/B 接線 + 帳本 §5 基線定義 5 的規則化)。
>
> 上位文件:[agent-benchmarks.md](agent-benchmarks.md) §5(AB0–AB5)、
> [agent-ic-baseline.md](agent-ic-baseline.md)(§6 基線定義、§7 執行序)、
> [cvdp-plan-v1.md](cvdp-plan-v1.md)(AB2)、[../tools/agentbench/README.md]
> (../tools/agentbench/README.md)(harness 契約)。

## 0. 心智模型(一句話)

> **benchmark = 測量儀,harness = 夾具,分數檔 = 記錄儀;自我改進 = 「固定
> 測量面 → 改一個變因 → 全量重測 → 逐題 diff 歸類 → gate 全綠才算數」的迴圈
> — 沒有 diff 與 gate 的改動一律不算數。**

## 1. 自我反思(2026-12-13/14 全線實測後)

### 1.1 什麼有效(保留並制度化)

| 做法 | 實測證據 | 制度化形態 |
|---|---|---|
| 鐵則 3 決定性產生器 | 16 題種子 → 209 題全量,同 cache 重跑必同 pack;兩次全量 run 209/209 零差 | 一切題目集只走產生器,禁手抄 |
| 兩次 run 零差當驗收線 | stub-copy 兩輪 209/209 逐題一致(result.json 僅 ts/wall 異)| 任何 harness 改動後重跑對照分數檔,PASS→FAIL = 迴歸(帳本 §6.5)|
| 校準先行才發佈題目 | AB3 timing 題在校準中發現「0.9ns 不破預設」→ 撤下;floorplan 題 good CLOSE 3/3 才收 | 題目三態實證(bad-如設計失敗 / good-可解)才入 pack |
| 官方公開解當正向控制 | ADB mux 5/5、ahuja 8/8 於本地模型全過;且因此抓到 binned/continuous 模型口徑差 | 公開解存在的題 = 轉錄時必跑一遍正向控制 |
| 手解一題走全流程 | CLA_0005 手解 PASS(7 修點)— context 修復流、params 面、TB 判準全部實走 | 新 verifier 面 = 至少一題人工端到端 |
| gate 即文檔 | verify 89 項含 6 個 agentbench 閘(demo good/bad、白名單拒收、starter 拒收)| 每個新 verifier 面 = 對拍閘進 verify(89 項兩輪全綠)|

### 1.2 什麼失效(逐筆 = 迴圈的燃料;對應 §2 分類)

| # | 失效 | 根因分類 | 當場修法 | 迴圈缺口(→ §4)|
|---|---|---|---|---|
| F1 | CVDP 萃取器改了 **4 輪**才收斂(靜默丟參數 → 複數 `parameters` 漏接 → 註解行中毒 → identifier 清單/var→key)| **萃取契約脆弱**:對異質上游碼的正則萃取,肉眼審無法證明完備 | 每輪全量重生 + 逐類統計對照;93 題拒收全歸類 | SL2:轉錄時自檢(見下),SL3:擴萃取解鎖 21+11 題 |
| F2 | **種子兩題靜默壞題**(penc_0013 計算參數沒轉進、MSHR_0001 隨機組態集)— v1 種子帶病上車,靠全量過濾重審才現形 | **無轉錄時自檢**:壞題在 pack 裡 = 永遠 FAIL,無人知覺 | v2 過濾改判 | SL2 核心動機 |
| F3 | **超時孤兒**:`head -1` SIGPIPE 殺掉 ab.py(監管者)→ 孤兒 vvp 燒 3 小時;`subprocess.run(timeout)` 只殺直屬 child,孫代活 | **監管者無自保**:timeout 語義只及一層 | killpg 行程群組終止(實證 8s 預算零殘留)| SL1:chaos 自檢把「監管者真的會收屍」變 verify 閘 |
| F4 | harness-of-harness 三連雷:`$2/$3` 變數錯位、BSD grep 無 `\s`、單檔 solution 保留原名不匹配 glob | **夾具自身無測試**:gate 只測 happy path,gate 的拒收路徑沒人測 | 逐個修 + 白名單拒收閘 | SL1:每個 verifier 的 FAIL 路徑也要有閘 |
| F5 | AB4 正向控制才暴露 **binned/continuous 模型口徑差**(官方解在本地 binned lib 查無箱 w=128µm)| **口徑漂移**只有拿真解對拍才現形 | 接線 combined/continuous lib | SL2:正向控制制度化(公開解必跑)|
| F6 | 平行 session 清掉 untracked 新檔(taskpack public/benches 兩度消失)| **未 commit = 裸奔** | 產物即 commit | 流程面:長跑中每完成一物即 commit |
| F7 | gcd_0023 掛死只在全量 run 被動發現(300s 預算兜住)| **題目品質無轉錄時探測** | 超時分類進 result.json(SL0)| SL2:stub 煙囪在轉錄時跑 |

### 1.3 反思結論(一句話)

> 本線的失效**沒有一件是 EDA 工具能力問題** — 全部是「測量系統自身」的問題:
> 萃取完備性、靜默壞題、監管者自保、夾具自測、口徑對拍。所以自我改進迴圈的
> 第一個受益者就是**測量系統本身**,其次才是 agent 能力分數。

### 1.2b 迴圈第一圈已實跑(2026-12-14;寫計畫前的事實)

「F3 超時孤兒」一案的完整閉環 = 本迴圈的實證範本:

```
量測  verify-final(全量 89)→ 0 超時;但 gcd_0023 歷史 run 有 3 小時孤兒
分類  harness-error(timeout 治理:run() 只殺直屬 child)
修    ab.py Popen(start_new_session) + killpg(SIGKILL) + 收屍(run/verify 兩路)
回歸  chaos 實證:gcd_0023 × 8s 預算 → 「行程群組已終止」+ 零殘留 vvp
確認  verify-final(防護版)89 pass / 0 fail / 0 skip EXIT=0
```
— 修完當晚全量 verify 再綠,且孤兒類絕跡:這就是 SL0–SL5 要制度化的形狀。

## 2. 失敗分類學(迴圈的羅盤)

`result.json.metrics[].class` 欄位(SL0 落地;verifier 寫進 AB_LOG,ab.py 判讀):

| class | 判準 | 誰的責任 | 迴圈動作 |
|---|---|---|---|
| `validity` | validity 閘擋下 | agent(沒交付)| 無(計分即可)|
| `compile-error` | iverilog/ngspice 編譯面失敗 | agent(或題目萃取錯)| 產生器重審該題 |
| `tb-fail` | sim 跑完、判準不過 | agent(設計錯)| 真題面:agent 改進的目標 |
| `timeout` | 預算強制 | agent 或題目(掛死)| agent 端:效率;題目端:TB 寫法審查 |
| `harness-error` | verifier 自身炸(缺檔/插件/進程被殺)| **我們** | **最高優先修**:任何 `harness-error` 題 = 迴圈警報,不計入能力分數 |

規則:**分數檔必須按 class 聚合**;`harness-error` > 0 的 run 不得宣稱能力分數。

## 3. 自我改進迴圈定義

```
[固定測量面]  pack @ commit + 分數檔 @ commit + agent = 固定 stub
      ↓ run(兩次,零差為準)
[量測]        result.json × N → 按 class 聚合 → 與分數檔逐題 diff
      ↓
[分類]        harness-error / 萃取缺口 / verifier 缺口 / 真題失敗(§2)
      ↓ 挑「我們的責任」類中最大桶
[修]          一個變因(萃取規則/verifier/模型口徑/預算)
      ↓
[回歸]        verify 89 全綠 + audit PASS + regression 零差 + chaos 閘綠
      ↓
[重測]        全量 run ×2(零差)→ 分數檔 diff:
              PASS→FAIL = 迴歸警報(必須解釋或回滾)
              FAIL→PASS / harness-error 減少 = 改進入帳
      ↓ 迴圈(每次只動一個變因;diff 可歸責)
```

## 4. 迭代計畫(SL0–SL5;每階段 = 一個變因 + 機判驗收)

| 階段 | 做什麼 | 用哪個 benchmark 面 | 機判驗收 |
|---|---|---|---|
| **SL0 分類感測** | ab.py 寫 `class` 欄位(§2 判準);`agentbench report` 按 class 聚合;分數檔重產含 class 分布 | CVDP 209(現有 result.json 重判)| 分數檔含 class 表;209 題 verdict 與現檔零差 |
| **SL1 chaos 閘**(監管者自保)| 4 支閘進 verify:①掛死題 × 短預算 → 行程群組終止 + 零殘留(實證同款);②白名單外 config 拒收;③stub 無副產物 → validity 拒收;④SIGPIPE 場景(detail log 全量落盤)| demo/cocotb2-demo + sky130 selftest | verify 89→93 全綠;chaos 閘本身跑 <60s |
| **SL2 轉錄時自檢**(殺靜默壞題)| 產生器在寫完 taskpack 後自跑:①公開解正向控制(ADB 類);②CVDP 類 = stub(context 複製)跑 verifier → 判「sim 有跑」(非 harness-error)才收題;③萃取器單元自檢(合成 runner 樣本 = §1.2 F1 的每個形)| CVDP 產生器 + ADB 產生器 | 重生 pack 後:209 題 verdict 與分數檔零差(改變僅限 harness-error 減少);合成樣本自檢全綠 |
| **SL3 解鎖桶**(coverage 迴圈)| ①cid007 synth/lint verifier(+37 題);②計算型參數安全算式評估(+21);③NONDET 題以 seed 固定 RNG 重判(+11)| CVDP 全集 | pack 209 → ~270;解鎖題各有 stub 煙囪;其餘題零差 |
| **SL4 A/B harness diff**(= AB5)| harness 變更 = 舊版 vs 新版各跑全量 → 逐題 verdict diff 進 docs(變更即 diff,不 leap of faith)| CVDP 209 全集 | 每次迭代階段的 diff 文檔落 docs/;兩版零差 = 行為不變證明 |
| **SL5 agent-in-loop**(能力分數)| `--cmd` 指向確定性 agent(含 harness 回饋的重試腳本)→ 第一次**高於 stub 基線**的能力分數;工具呼叫計數 shim(AB1b)量效率 | CVDP 209 + AB3 + AB4 | 分數檔新增 agent 欄;PASS 數 > 0 並附逐題失敗分類;兩次 run 零差仍成立 |

非目標(本計畫外):LLM 評審題(帳本 §5)、Xcelium 面、heavy agentic 集(另立計畫)。

## 5. 與現有驗收的接線

- 迴圈的「回歸」步 = 既有三件套(verify 89 / regression / audit),不新增平行體系。
- 迴圈的「量測」步 = 既有分數檔規則(帳本 §6.3/6.5)強化為 class 聚合 + diff 文檔。
- 每階段完成 = todo.md 對應列刪除 + 本檔 §4 表標 ✅ + 分數檔/基線三件套照 AGENTS 驗收。
- linux 89-gate 全測 = 下輪 baseline linux(與本計畫獨立,先到先收)。

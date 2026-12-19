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
> [cvdp-plan-v1.md](cvdp-plan-v1.md)(AB2)、[baseline-metrics.md](baseline-metrics.md)
> (五構面 baseline 彙總頁)、[../tools/agentbench/README.md]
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
| F8 | **SL5 探針(2026-12-15/16):63 題派了 84 次**、至少 10 題同檔被多個代理輪流覆寫、1 題半定稿期被誤驗 — 使用者直觀「子代理怎麼都失敗」 | **runner 把長考誤診為掛死**:平台「15 分鐘無進度」stall 報告被當死亡 → 盲重派;實際 GLM-5.4 甦醒窗口 25–157 分,原案沒死,重派只是多一個寫入者,而所有嘗試共用同一個 `solution/` | 15 分不動作、25–32 分零落檔才重派、收兵令 + final-state 重驗 | 派工協定 v2:**stall ≠ 死亡**(死證或 45 分預算到期且零落檔才重派)+ **每嘗試獨立目錄** + `DONE` 標記收案(§4.6;SL5 行)|
| F9 | 帳本把 gcd_0045 記成 FAIL/timeout,**其實是 PASS** — 收案後第二次全量重驗才抓到 | **收案條件錯**:「定稿重驗」後 68 分鐘第 3 派才落盤覆寫;「沒有動靜」被當成「全部終止」 | 更正為 37/63;更正後終態兩次全量 verify 63/63 零差 | 收案必經步 = 每個派工有終止證據 → **收案後全量重驗對帳**(63 題 106 秒,最便宜的保險)|
| F10 | 大生成量題的代理**無聲死**:VGA ×3、ahuja ×2、encoder / gcd45 前二派零產出 | **任務書 × 模型上限**:「單次回覆寫出完整交付」+ `thoughtLevel: max` → 推理 + 全檔內容超過單次回覆輸出上限(response exceeded output token maximum),死前不落檔 | 「一次寫好」nudge(中量題 100% 交付;大量題仍死)| 派工契約改**先落盤再完美**:開工先寫可編譯第一版、每回覆一件事、大檔分段寫(§4.6)|
| F11 | 報告寫「cid007-synth 面 0/3 = 最難題型」,**實際 synth 閘一次都沒跑到** | **判讀錯置**:verifier「第一個 FAIL 即停」下,把抽樣層(題型)當成失敗面(哪個 verifier)| 報告更正(§4 判讀 3):synth 面 agent 能力 = 未測 | 分層統計的失敗歸因一律以首個 FAIL verifier 為準 |
| F12 | 26 個 agent 失敗裡至少 4 題(lint 2 + 編譯 2)是「有回饋就一分鐘」的失敗,單發協定卻全記為能力不足 | **協定限制**:禁工具 + 單發 = 盲寫;單發分數量的是「盲寫」,不是「設計」 | —(非 bug;量測協定的邊界)| agent-in-loop 落地:`ab.py feedback` + `run --rounds`(§4.6)+ `feedback-1` 協定實測(SL5 行)|
| F13 | 回饋重試時 runner 在提示裡把回饋行的 `10000` 解讀成「4-bit 全 1 = 16」(simple_spi),代理照提示改 | **runner 越權解讀回饋**:主代理自己換算數值;提示的權威性高於回饋行 | 提示改為只逐字引用 `feedback.md` | 任務書範本固定「逐字引用」段(pitfalls)|
| F14 | 11 個翻轉裡 3 個在 59 / 80 / 91 分才到 — 45 分預算會少收 3 題 | **預算偏緊**:首輪長考壓不住(提示寫「開工即落盤」仍 15 分鐘不動)+ `DONE` 前還有一輪長考 | 兩個口徑並記(預算內 45 / 終態 48) | 預算放寬到 60–75 分、硬停 90 分(下一輪變因)|
| F15 | 禁工具下,回饋重試把功能 1/2 改成編譯不過還落 `DONE`(perf_counters)| **盲改**:代理看不到編譯結果,改完自認完成 | 第二輪給編譯診斷 → 一行修回 1/2 | 一輪回饋 ≠ 保證進步;開放工具 = 待測變因 |
| F16 | synth 面積閘 / 類比量化閘的第二輪 45 分只複製底稿就停(encoder、vga、analog mux)| **回饋只有數字、沒有診斷**:代理不知道哪裡耗面積、為什麼串音不夠 | 如實記零進展 | 開放工具迴圈(yosys 逐模組面積 / ngspice 重跑)= 下一個變因 |
| F17 | 兩題的回饋資訊量不足:digital_stopwatch_0012 的 TB 只印 `test_timer failed`(無期望/實際值);static_branch_predict 的規格 Interface 段漏列 `register_addr_i`(TB 以名稱存取),例題與標準解碼不一致(agent 回報)| **題目側品質**:TB 診斷輸出貧乏 / 規格與 TB 不一致 | 如實記;agent 自行補埠仍 FAIL | 候選 SL2 重審題(規格 ↔ TB 一致性檢查)|
| F18 | SL4 A/B 的 B 面改用相對路徑 `sweep --roots …` → 3 題變 harness-error / compile-error(`cp: … No such file`;絕對路徑時 275/275 零差)| **路徑口徑不一致**:`_find_packs` 回相對 pack 路徑 → `AB_SRCS` 相對 → verifier 的 cwd 是 rundir | pack 路徑與 `AB_SRCS` 一律 abspath;selftest 第 12 斷言(相對 roots 對含 `srcs` 的 pack 依賴源不失效)| A/B 的 B 面要換呼叫形式(路徑寫法也是介面)|
| F19 | verify.sh 執行中改了 ab.py(「長跑中編輯腳本」舊坑復發 +1)| **修正與驗證並行**:同一輪又改被測物又跑驗證 | 對終態 code 重跑 verify 96/0/0 + audit PASS | 驗證開跑後凍結被測檔;舊坑計數如實 +1(baseline-metrics §3.2)|
| F20 | ahuja pack 沒有公開 deck(`public/starter/testbench/` 只有 README.md)→ `sc spice` 對該題沒有現成 deck 可跑 | **轉錄缺口**:AB4 兩題只有 analog mux 帶 starter deck | 任務書改為 agent 自備 deck(`sc spice <deck>`) | SL2 重審:公開面完整性(README 提到、檔案不在)|
| F21 | `ab.py check`(AB5 污染檢查)對 agent 產物 64 筆命中,逐筆看全非洩漏 | **結構性誤報**:模組名 = synth 面 `before/<top>.sv` 檔名 stem;測例函數名 = hidden TB 檔名 stem(回饋通道本來就給)| toolloop 洩漏稽核改看「私有專有詞」(`tl_leak_audit.py`:只存在於私有 TB、且不在公開面 / 回饋 / 上一輪交付 / 題目宣告的識別字)| AB5 對 agent 產品的判準要分「私有檔名衍生詞」與「私有內容詞」|
| F22 | `selfcheck.jsonl` 的 `rc` 欄在 compile / sim 是 iverilog 的**錯誤數**(實測 rc 28 ↔ 28 個 error),不是 0/1 | **記錄欄位語義未定義**:直接落工具 returncode(iverilog 以錯誤數為 exit status)| 讀表一律以 `rc != 0` 判;harness 端正規化列小修 | 記錄欄位語義寫進 README(selfcheck 段)|
| F23 | 工具迴圈開了,14 題 **0 / 14**,自檢只用了 23 / 280 次;每題 1–3 輪就到硬停 | **瓶頸不在工具**:工具呼叫 129 次合計 14.6 秒;完成的模型請求 69% 時間在等首 token(`variant max` 每步思考 5–20 分),90 分內每個 agent 只走 4–9 步 | 如實記零增益;用量改查 usage DB(逐請求 ttft)| SL5-b ②:下一個變因 = 每步思考量(`variant`)與 / 或並發數,同題同工具只換這件 |
| F26 | 降思考量後 toolloop 同 14 題 0 → **4**,但 token ×9.6、45 分口徑只 1 / 14、`finish_reason = length` 7 次復發、2 題工具呼叫超額(49 / 65)| `variant max` 的長考解掉了(等首 token 69% → 14%),瓶頸搬到**生成側**:86% 時間在生成、23 個單回應 ≥ 5 萬 token;任務書的「工具呼叫 ≤ 40」沒有機制強制 | 分數如實記並標協定;工具呼叫上限改由 runner 端計數器強制(shim);下一個變因 = 單回應輸出上限 / 大檔拆步 | SL5-b ② ✅(§1.2e);SL5-b ④ 候選 = 生成側上限 |
| F24 | 自備 TB 的 16 次 sim 有 **13 次 rc 0**,而交付全部仍過不了隱藏 TB(含 3 題交付根本沒改)| **自寫 TB 自證**:TB 驗的是 agent 自己對規格的讀法;assert 級回饋不足以讓 agent 寫出「會紅」的 TB | 如實記;任務書的「寫 TB 重現失敗」改列為待設計 | 回饋通道要帶**可重現的失敗情境**(或公開面參考向量)才有訊號 — 候選 SL2 / 回饋通道變因 |
| F25 | 硬停(TaskStop)的 agent 沒有完成通知,用量(工具 / token / 時間)記不到 | **收案口徑缺口**:killed 代理只有一行「stopped」 | 唯讀查 ZCode 本機 usage DB(`model_usage` / `tool_usage`,by 子 session)逐請求補算 | 用量與時間拆分(ttft / 生成 / 工具)常態化 — 判別排隊 / 長思考 / 工具慢的直接證據 |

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

### 1.2c 迴圈第二圈已實跑(2026-12-16;SL5 agent-in-loop)

```
量測  GLM-5.4 單發探針 63 題面 = 37/63(協定 = 禁工具、零回饋、單發)
分類  §1.2 F8–F12:派工層 3 類(stall 誤診 / 多寫入者互撞 / output-token-max)
      + 判讀錯置 1 + 協定限制 1(單發盲寫)
修    一個變因 = harness 回饋通道(feedback + run --rounds + AB1b 呼叫計數 shim
      + report 依題視圖 + sweep/diff;selftest 五 → 十斷言)
回歸  verify 96/0/0 兩平台 + audit PASS;SL4 A/B:stub 268/268、agent 63/63 零差
重測  同 26 個 FAIL 題各派 1 次(assert 級回饋;runner 協定 v2):
      37 → 48/63(45 分預算內 45);第二輪 5 題 → 49/63
入帳  baseline-metrics §0⑤ / §3.2 / §5 / §6;探針報告 §7–§8
```

— 第二圈的修正讓**分數**動了(+12),而第一圈(SL0–SL4)動的都是測量系統本身;
兩圈都遵守「一次一個變因 + 機判 diff 入帳」。新的燃料:45 分預算太緊(3 個
翻轉晚到)、synth / 類比面的回饋只有數字沒有診斷、TB 不印期望值、規格漏列埠。

### 1.2e 迴圈第四圈已實跑(2026-12-19;SL5-b ② 降思考量)

```
量測  同 14 個 FAIL 題、同 toolloop-1 任務書與工具;唯一變因 = thoughtLevel max → high、並發 ≤ 4
分類  協定 × 模型上限 2(生成側寫滿上限 F10、工具呼叫上限無強制)+ harness 面 2(sc 包裝空陣列、
      analog 題的 sc 編譯檢查無意義)+ 流程面 1(profile 未熱載入 → 試派 variant 不對)
修    runner 端:每派必驗 usage DB variant;收案腳本指到 tl2/(harness 本輪未改)
結果  0/14 → 4/14;63 題面 49 → 53/63;45 分口徑 1/14;token 5.19M → 50.1M;DONE 0 → 12
回歸  harness 未改 → SL4 A/B 沿用上一輪;收案後 63 題全量重驗對帳差 0
```

### 1.2d 迴圈第三圈已實跑(2026-12-17;SL5-b ① 工具迴圈)

```
量測  同 14 個 FAIL 題(上一圈終態)→ 開放 agent 端自檢工具迴圈(selfcheck,上限 20 次/題)
分類  §1.2 F18–F25:harness 面 3(相對 roots 依賴源、AB5 對 agent 產品誤報、iverilog exit
      status)+ 轉錄面 1(ahuja 無公開 deck)+ 流程面 1(長跑中編輯腳本復發)
      + 協定 × 模型上限 2(每步思考量、自證的自備 TB)
      + 收案口徑 1(硬停 agent 無用量通知 → usage DB 補算)
修    harness:ab.py selfcheck(compile/lint/synth/sim/spice + 呼叫預算)
      + pack 路徑 / AB_SRCS 絕對化;selftest 十一 → 十二斷言
回歸  verify 96/0/0 兩平台 + audit PASS(代碼 8c7ba91ba;darwin + linux docker 斷網)
      SL4 A/B 零差:stub 275/275、agent 面 63/63(49 題新舊碼 + 14 題收案帳對帳)
重測  14 題各派 1 次:0 / 14(45 分口徑亦 0);63 題面 49 / 63 不變(五桶 49/13/1/0/0)
      時間去哪了:工具 129 次 14.6 秒;完成請求 69% 在等首 token;length ×5(125 分全損)
入帳  baseline-metrics §0②③⑤ / §2 / §3.2 / §4 / §5 / §6;探針報告 §9
```

— 第三圈的修正落在 harness(工具迴圈落地),**分數沒動** — 但量到了變因的順序:
迴圈的瓶頸是每步思考量(`variant max`),工具還沒輪到。零增益也是一圈:量測系統多了
`selfcheck`、用量可從 usage DB 補算、瓶頸從「猜」變成「有分位數」。新的燃料:
思考量 / 並發(下一個變因)、自備 TB 自證、回饋要帶可重現的失敗情境。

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
| **SL0 分類感測** ✅(2026-12-14,`ce0bbbc62`) | ab.py 寫 `class` 欄位(§2 判準);`agentbench report` 按 class 聚合;分數檔重產含 class 分布 | CVDP 209(現有 result.json 重判)| 分數檔含 class 表;209 題 verdict 與現檔零差;五桶首份計數落 `baseline-metrics.md`(**構面 ②③**)|
| **SL1 chaos 閘**(監管者自保)✅(2026-12-14,`050d4b870`) | 4 支閘進 verify:①掛死題 × 短預算 → 行程群組終止 + 零殘留(實證同款);②白名單外 config 拒收;③stub 無副產物 → validity 拒收;④SIGPIPE 場景(detail log 全量落盤)| demo/cocotb2-demo + sky130 selftest | verify 89→93 全綠;chaos 閘本身跑 <60s(**構面 ②④**) |
| **SL2 轉錄時自檢**(殺靜默壞題)✅(2026-12-14;實測:`harness-error` 1→0、overall 交集 202 題零差;**測量面 209→208**(新拒 7 + 解鎖 6,超出原驗收字面 — 轉錄正確性演進,詳 baseline-metrics §6)| 產生器在寫完 taskpack 後自跑:①公開解正向控制(ADB 類);②CVDP 類 = stub(context 複製)跑 verifier → 判「sim 有跑」(非 harness-error)才收題;③萃取器單元自檢(合成 runner 樣本 = §1.2 F1 的每個形)| CVDP 產生器 + ADB 產生器 | 重生 pack 後:209 題 verdict 與分數檔零差(改變僅限 harness-error 減少);合成樣本自檢全綠(**構面 ②③④**) |
| **SL3 解鎖桶**(coverage 迴圈)✅(2026-12-14;`e07e854d4`+`65c483a81`;實測:測量面 208→**268**(解鎖 60:評估器 +20、cid007 face +40;原計畫 +69 估計基於 v1 舊拒收分布,SL2 後權威桶 = cid007 37+3、ambig 17、bad_params 11;白名單外 8 題維持拒收不硬湊)| ①決定性評估器(seed 固定 RNG SEED=20261214 + 白名單算式,literal 快路徑不變);②cid007 synth/lint face(官方 compose 第二 service;判準軸逐題解析 MODE/STRICT_REGEX/ASSERT_RC;before 重 synth 基線 = 口徑差已記)| CVDP 全集 | 既有 208 題 byte-identical;兩輪 sweep **268/268 零差**;harness-error 維持 **0**;官方 runner oracle 對拍 20/20;S0 樣本 78(56+22 face);煙囪全量 268 reject=0;verify 93→**95** 兩平台(darwin 95/0/0 + linux 容器 95/0/0,`PHASES=verify` u22gcc13 標準樹)(**構面 ②③⑤**)|
| **SL4 A/B harness diff**(= AB5)✅ 協定落地 + 首次實跑(2026-12-16) | 協定收進 repo:`ab.py sweep`(全 pack 逐題 run — 基線掃描從 repo 即可重現,不再靠 repo 外臨時腳本)+ `ab.py diff <舊 results> <新 results>`(依題分數逐題 diff;`PASS→FAIL` = rc 1);**變更即 diff**:舊版結果為 A、新版對同一測量面跑 sweep / verify 為 B,摘要落 `baseline-metrics.md` §6 | 全 pack 275(stub)+ agent 面 63 | 首次實跑(本輪 harness 變更:feedback / rounds / 呼叫計數 / report):stub 面 **268/268 零差**(A = `_builds/sl3-full/sweep1`,B = `_builds/sl4-ab/sweep-new`;另 7 個 demo/seed pack 是舊 sweep 沒涵蓋的單邊)、agent 面 **63/63 零差**(run3 舊碼 vs run4 新碼);工具鏈未動 → 本輪無 build wall-time 對照(**構面 ②③④**;① 待工具鏈變更時才計)|
| **SL5 agent-in-loop**(能力分數)✅ 於 63 題分層樣本面實跑(2026-12-16;全量 268 待排)| harness 回饋通道(`ab.py feedback`:private 判決訊號的白名單過濾,level = outcome / assert)+ `run --rounds` 重試迴圈 + AB1b 工具呼叫計數 shim(rundir shim,`rounds.json` 記 `calls`)+ runner 端派工協定 v2(stall ≠ 死亡、每嘗試獨立目錄、`DONE` 快照收案、收案後全量重驗;探針報告 §5/§8)| CVDP 60 分層樣本 + AB3 1 + AB4 2 = 63 題 | 分數(標協定,`comparable: no`):單發 **37/63** → feedback-1 **48/63**(45 分預算內 45/63)→ feedback-2 **49/63**;逐題失敗 class 分布入帳、`harness-error=0`;AB1b:工具呼叫中位 7/派(上限 12)、token 中位 38.5 萬/派;「兩次 run 零差」在 agent 面的定義 = **量測管線對固定落盤產物零差**(run2≡run3≡run4,63/63)— agent 本身非確定性,重派重跑的分數不保證相同;全量 268 的 agent run 成本 = 億級 token,待排(**構面 ②③⑤**)|
| **SL5-b ① 工具迴圈**(能力分數;第二個變因)✅ 實跑(2026-12-17;結果 = 零增益 + 瓶頸判定;`dbb23ba12`+`5c1885e79`+`8c7ba91ba`)| harness:`ab.py selfcheck`(compile / lint / synth 面積 / sim 自備 TB / spice;呼叫預算 = AB1b agent 端計數;永不跑私有 verifier)+ pack 路徑絕對化;selftest 十二斷言;runner 端包裝腳本 + 洩漏稽核(私有專有詞)| feedback 終態的 14 個 FAIL 題(CVDP 12 + AB4 2),各派 1 次 | **0 / 14**(45 分預算口徑亦 0),63 題面 **49/63 不變**(五桶 49/13/1/0/0);自檢 23/280、洩漏稽核 0、`harness-error=0`;回歸 verify 96/0/0 兩平台 + SL4 A/B 零差。時間拆分(usage DB):工具 14.6 秒、完成請求 69% 在等首 token、`length` ×5 → **瓶頸 = 每步思考量,下一個變因 = `variant` / 並發**(探針報告 §9;**構面 ②③④⑤**)|
| **SL5-b ② 降思考量**(能力分數;第三個變因)✅ 實跑(2026-12-19;runner 端,無代碼變更;`comparable: no`)| 變因只有 `thoughtLevel` max → high + 並發 ≤ 4;agent 定義 `subagent-glm54-high`,每派以 usage DB 的 `variant` 欄驗證 | feedback 終態的 14 個 FAIL 題,各派 1 次 | **4 / 14**(45 分口徑 **1 / 14**),63 題面 **53 / 63**(五桶 53 / 9 / 0 / 0 / 0);0 退步、1 失敗面修回;`DONE` 12 / 14、自檢 110 / 280、對帳零差、洩漏 0、`harness-error=0`;等首 token 中位 668 → 2 s(69% → 14%)、`length` 7 次、token **50.1M**(×9.6)、工具呼叫超額 2 題 — 探針報告 §10 |

### 4.1 構面↔階段覆蓋矩陣

| 構面 | SL0 分類感測 | SL1 chaos 閘 | SL2 轉錄時自檢 | SL3 解鎖桶 | SL4 A/B diff | SL5 agent-in-loop |
|---|---|---|---|---|---|---|
| **① 建置更快** | — *(冷/暖 build 基準另於 §4b 補測)* | — *(僅控 chaos 閘 <60s)* | — | — | diff 紀錄納 build wall-time 守不退化 | — *(AB1b 僅量 agent 端效率)* |
| **② 品質更穩** | 209 題零差驗證 | verify 89→93 全綠 | 重生 pack 209 題零差 | 既有 209 題零差 + 新題煙囪 | 兩版全量零差證明 | 兩次 agent run 零差 |
| **③ 錯誤更少** | `class` 5 桶感測落地 | — *(防錯機制落 ④)* | 殺靜默壞題(`harness-error` 降) | 收斂萃取/verifier 缺口 | 逐題 class 翻轉對帳 | 失敗按 class 歸因(`harness-error=0`) |
| **④ 流程更順** | — | 4 支 chaos/收屍閘進 verify | 轉錄流程內建三類自檢 | — | 變更即 diff 落檔(禁盲改) | — |
| **⑤ Agent 解題** | — | — | 正向控制確保題目可解 | 測量面 208→~270 題 | — | 首次 PASS > stub 基線(AB2+AB3+AB4) + AB1b |

> 覆蓋缺口備註:SL0–SL5 主軸是測量系統與 agent 迴圈,**未設 ① 建置提速專屬階段**(僅於 SL4 納入 build wall-time 回歸門禁)。① 的主動優化須先補齊 `builder/common.sh` `run_component` 逐組件計時基線(見 §4b),再以同一套「量測 → 改單一變因 → 回歸 → diff 入帳」迴圈另排迭代。

非目標(本計畫外):LLM 評審題(帳本 §5)、Xcelium 面、heavy agentic 集(另立計畫)。

## 4b. 五構面 baseline 對照表(迭代成效的機判證明)

每一輪迭代都必須在下列五個構面中,對目標構面給出「**baseline 現值 → 迭代後新值**」的機判 diff,同時確保其餘構面無退化:

| 構面 | 指標定義(機判) | baseline 現值 | 證明形式(迭代後 diff 落點) |
|---|---|---|---|
| **① 建置更快**<br>(toolchain build faster) | `tools/build.sh` 全量 wall time(s),**冷建**(清 `_builds/`+`_libs/`+`output/stage`,**不開 ccache**)與**暖迭代**(重編單組件/ccache)分開計;逐組件耗時(s)以 build log 為量測點 | 全量冷/暖 wall time 與逐組件耗時:**待測**(`builder/common.sh:52-87` `run_component` 尚未印單組件秒數;量測指令:darwin `rm -rf _builds _libs output/stage && time tools/build.sh`、linux `tools/test-linux-docker.sh` 補記 `run_component` 秒數)。**已證明的加速槓桿**:ccache 暖迭代實測 **23×**(`yosys` 229s→10s,命中率 95–97%,linux docker volume 樹;全測判準不開 ccache) | `docs/baseline-metrics.md` §1(冷/暖與 Top 慢組件對照表,附平台/硬體/NPROC/git sha;冷建或暖迭代縮短且三件套綠 = 改進入帳) |
| **② 品質更穩**<br>(quality more stable) | `tools/verify.sh` 總閘數與 pass/fail/skip(閘數不減、0 FAIL/0 SKIP);`tools/regression.sh` 兩平台 0-FAIL 維持;`tools/audit-offline.sh` PASS;同 commit 兩次 run 零差(`sweep1 ≡ sweep2`) | darwin:verify **89/0/0**(兩輪實測綠,含 klayout CLI,`docs/agent-ic-baseline.md:54`)、regression **64 PASS / 0 FAIL / 2 SKIP**(1666s @ `7d94963bb`,`docs/regression-baseline-darwin-arm64.md`)、audit PASS。linux:A6 樹 `0f27cf090` verify **77/0/0**、regression **66/0/0**(2667s,`docs/regression-baseline-linux-arm64.md`)、audit PASS;現行 89-gate 樹 **待測**(量測:`tools/baseline.sh linux`)。兩次 run 零差:CVDP **209/209 零差**(`docs/agentbench-cvdp-baseline.md:7-8`);AB3/AB4 **待測** | 原始明細由 `tools/baseline.sh local`/`linux` 重生 `docs/regression-baseline-<os>-<arch>.md`(附逐 suite diff);跨迭代閘數/0-FAIL/零差趨勢落 `docs/baseline-metrics.md` §2 |
| **③ 錯誤更少**<br>(less error) | §2 失敗分類學 `result.json.metrics[].class` 五桶分布(`validity`/`compile-error`/`tb-fail`/`timeout`/`harness-error`),重點追蹤 **`harness-error` 桶歸零**;`docs/pitfalls.md` 迭代新增列數(新坑 = 正常探索流量)與**舊坑復發次數**(同根因再踩 = 退化,目標 0) | `result.json` `class` 分布:**待測**(SL0 未落地,`tools/agentbench/ab.py:120-121,157-166` 無 `class` 欄;量測:SL0 落地後重跑 `agentbench report` 聚合 209 題)。現僅有 `gate` 粗分(`docs/agentbench-cvdp-baseline.md:27-241`):validity-FAIL **142** / tb-FAIL **66** / timeout-300s **1**(`gcd_0023`)。`docs/pitfalls.md` 累計 **129 列**(其中「Benchmark harness 與 klayout CLI」節 **8 列**,含兩輪 agentbench 新增:SIGPIPE 殺監管者、BSD grep `\s`、變數錯位、孤兒收屍,`docs/pitfalls.md:203-216`);每迭代新增/復發數自 SL0 起計(**待測**) | `docs/agentbench-cvdp-baseline.md` 自 SL0 起增列 class 聚合表;每迭代五桶計數 diff(`harness-error` 降幅)與 pitfalls 流量/復發計數落 `docs/baseline-metrics.md` §3 |
| **④ 流程更順**<br>(workflows less problem) | SL1 chaos 閘覆蓋數(`tools/verify.sh` 內監管者自保 + 拒收路徑閘,目標 **4/4**);每迭代**孤兒進程殘留數**(F3 類,目標復發率 = **0**)與**長跑打斷/未落盤事故數**(背景 job 打斷、未 commit 檔遺失、執行中改腳本,目標 = **0**) | SL1 chaos 閘:**0/4**(註:既有 verify 89 閘另含 3 筆拒收對拍 — selftest 無產物、orfs 白名單、ngspice starter,`tools/verify.sh:499-583`,掛死收屍與 SIGPIPE 場景閘皆為 0)。孤兒進程(F3 類):歷史實害 **1 次**(`gcd_0023` 3h 孤兒,`docs/pitfalls.md:213,221`)→ **第一圈已修並實證**:`killpg` 終止行程群組,`gcd_0023 × 8s` 預算 **0 殘留 vvp**(本檔 §1.2b,`tools/agentbench/ab.py:28-39`)。長跑打斷/未落盤事故:歷史已記案(`AGENTS.md:74`、`docs/pitfalls.md:190`、本檔 §1.2 F6);自 SL0 起逐迭代計數(**待測**) | SL1 4 支 chaos 閘進 `tools/verify.sh`(機判 0 殘留 + 拒收全綠);每迭代覆蓋數、殘留檢測與流程事故計數落 `docs/baseline-metrics.md` §4 |
| **⑤ Agent 解題**<br>(agent solve problem improve) | 固定測量面(AB2 CVDP 209→~270 + AB3 sky130 1 + AB4 ADB 2)之真 agent **PASS 數 / 總題數**(stub 下限 → agent 分數,SL5),必附**逐題失敗 `class` 分布**(`harness-error = 0` 才准計分)、兩次 run 零差與工具呼叫次數(AB1b) | **stub 下限**:AB2 CVDP **0/209**(零差,`docs/agentbench-cvdp-baseline.md:13-16`);AB3 `gcd-floorplan` **0/1** *(bad 拒收已進 verify,正式 stub run **待測**)*;AB4 ADB `mux`+`ahuja` **0/2** *(starter 拒收已進 verify,完整 stub run **待測**)*。**正向控制(可解性上限,非 agent 分數)**:CVDP 3 題 PASS(`8x3_priority_encoder`/`16qam_mapper`/`Carry_Lookahead_Adder`=CLA_0005),AB3 good **CLOSE 3/3**(`docs/agent-ic-baseline.md:64`),AB4 官方解 `mux` **5/5**、`ahuja` **8/8**(`docs/agent-ic-baseline.md:54,65`)。**agent 分數**:**待測**(SL5;量測:`agentbench.sh run` 全集 ×2) | SL5 於 `docs/agentbench-cvdp-baseline.md` 新增 agent 欄與逐題失敗 class 分布;跨 AB2+AB3+AB4 的 `stub → agent` 分數與 class diff 彙總落 `docs/baseline-metrics.md` §5 |

## 5. 與現有驗收的接線

- 迴圈的「回歸」步 = 既有三件套(verify 89 / regression / audit),不新增平行體系。
- 迴圈的「量測」步 = 既有分數檔規則(帳本 §6.3/6.5)強化為 class 聚合 + diff 文檔。
- **五構面 baseline 存放慣例(單一彙總頁 + 原始明細就地留存)**:
  - 既有原始明細檔維持各自單一真相源、不重複抄錄:`docs/regression-baseline-<os>-<arch>.md`(66 suite 明細,由 `tools/regression.sh` 自動覆寫重生)、`docs/agentbench-cvdp-baseline.md`(CVDP 209 題逐題表與 SL0 起的 class 分布)、`docs/pitfalls.md`(坑索引)。
  - 跨五構面的聚合對照表(baseline → 迭代新值,含 ① build wall time、③ pitfalls 流量/復發、④ chaos 閘與流程事故、⑤ AB2+AB3+AB4 總分數)與 SL4 A/B diff 摘要統一落單一彙總頁 **[docs/baseline-metrics.md](baseline-metrics.md)**。
  - **選擇理由**:(1) `docs/regression-baseline-*.md` 由腳本自動重產,無法手併其他構面;(2) `docs/agentbench-cvdp-baseline.md` 職責單一(CVDP 逐題分數檔),塞入 `build.sh` 秒數或流程事故會造成檔名與職責錯位;(3) 用唯一一張彙總帳本集中收斂 SL0–SL5 跨迭代 diff,可避免每個構面或每輪迭代各生零散檔案造成文件碎片,每次迭代 commit 只需隨附 `docs/baseline-metrics.md` diff 即可機判審計。
- 每階段完成 = todo.md 對應列刪除 + 本檔 §4 表標 ✅ + `docs/baseline-metrics.md` 追加該輪 diff + 分數檔/基線三件套照 AGENTS 驗收。
- linux 89-gate 全測 = 下輪 baseline linux(與本計畫獨立,先到先收)。

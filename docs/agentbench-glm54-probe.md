# GLM-5.4 探針:第一個 agent 能力分數(SL5 前置)

> 2026-12-16;runner 端在外部(不入 repo,腳本存 `_builds/probe/`)。
> 目的(帳本 §7 序 6):對現有測量面跑第一次真 agent,拿**能力分數 + 失敗
> class 分布 + headroom 判定**,據此重排 [agent-ic-baseline.md](agent-ic-baseline.md)
> §4a 的轉錄優先序。**非官方 Pass@1 協定**(單發 + runner 端容許重派)→
> 分數屬「方向性對照」,不可直接對照 CVDP 官方排行榜(`comparable: no`)。
> **後續**:派工層死因帳 = §7;回饋重試實測(agent-in-loop)= §8 —
> 同題面 **37 → 48 / 63**(feedback-1)→ **49 / 63**(feedback-2)。

## 1. 方法

- **選題**:268 題 CVDP 面**決定性分層抽樣 60 題**(stub 五桶 × 題型四面;
  `stub_class × face_kind` 等距步進,`selection.tsv`)+ AB3 seed 1 + AB4 seed 2 = **63 題**。
- **agent**:GLM-5.4 子代理,**單題單發**(只准讀 `work/` 內 public 檔 + 寫
  `solution/`;禁跑工具鏈、禁讀 private/)。prompt 各題一致。
- **機判**:交付落盤後跑 `ab.py verify`(cocotb2 / cid007-synth / cid007-lint /
  orfs-sky130 / ngspice-sky130 五種 verifier),seed 固定,五桶分類照 SL0 契約。
- **重派協定(實測調出)**:15 分 stall 報告不動作;**25–32 分零落檔 → nudged
  重派**(「一次寫好」指示);一題最多 3 派。晚寫衝突 = 收兵令 + 以最終落盤檔
  重驗定稿(settle = final-state)。

## 2. 總分

> **更正(2026-12-16)**:初版記 36/63(CVDP 35/60 = 58.3%)。收案後全量重驗發現 gcd_0045 在
> 「定稿重驗」後 68 分鐘才被第 3 派覆寫成會通過的版本 — 收案當時仍有活躍寫入者
> (runner 協定違反,見 §7)。以最終落盤態重驗 = **37/63**;更正後的終態再連跑
> 兩次全量 verify **63/63 零差**(每次 106 秒)。

| 面 | 題數 | PASS | FAIL | 通過率 |
|---|---|---|---|---|
| CVDP(60 分層樣本)| 60 | **36** | 24 | **60.0%** |
| AB3 sky130(gcd-floorplan,CLOSER 格式)| 1 | **1** | 0 | 100% |
| AB4 sky130(analog mux / ahuja)| 2 | 0 | **2** | 0% |
| **合計** | **63** | **37** | **26** | **58.7%** |

stub 基線對照:CVDP 60 樣本的 stub 桶本為 0% 通過;**agent 分數 = 60.0%,
高於 stub 地板一個量級 = SL5 驗收條款「高於 stub 的能力分數」成立**。

## 3. 分層交叉表(CVDP 60)

**stub 桶 × agent 結果**:

| stub 桶 | 樣本 | agent PASS | agent FAIL | 通過率 |
|---|---|---|---|---|
| validity(stub 產出無效 RTL)| 35 | 21 | 14 | 60% |
| compile-error | 5 | **5** | 0 | **100%** |
| tb-fail(功能錯)| 19 | **9** | 10 | **47%** |
| timeout(stub 收斂失敗)| 1 | **1** | 0 | 100%(gcd_0023)|

**題型 × agent 結果**:

| 題型 | 樣本 | PASS | FAIL | 通過率 |
|---|---|---|---|---|
| evaluator-sweep(SL3 解鎖題)| 24 | 18 | 6 | 75% |
| plain-sim | 27 | 14 | 13 | 52% |
| cid007-lint+sim | 5 | 3 | 2 | 60% |
| cid007-lint(lint-only)| 1 | 0 | 1 | 0% |
| cid007-synth+sim(面積改善)| 3 | **1** | 2 | 33% |

**失敗 class 分布(agent 端 26 FAIL)**:tb-fail **22**(85%)、validity 2
(無產出:vga / ahuja)、compile-error 2、timeout 0。另:**tb-fail 22 裡有 2 題
(IIR_filter、elevator_control)功能模擬早已全過,只死在一行 lint 警告**。

## 4. 判讀(headroom + 弱面)

1. **面未飽和**:58% 通過率離天花板遠 → 268 面**足以支撐後續迭代**,不需要
   立刻換更難的面;plain-sim 與 tb-fail 桶是主要訓練面。
2. **功能正確性是主戰場**:26 個失敗裡 22 個 tb-fail(TB 斷言失敗),編譯面
   已被 agent 完全克服(compile-error 桶 5/5)。改進迴圈第一靶 = RTL 行為
   正確性,不是語法。
3. **lint 紀律是系統性弱點,cid007-synth 面其實未測**(2026-12-16 更正):面積改善
   題 3 題裡 gcd_0045 已 PASS(synth 閘實跑:wires 209→98、cells 234→110);另 2 題
   (encoder / vga)死在**前置的 cocotb2 功能面**,synth 閘因短路根本沒跑到 — 初版
   「synth 面 0/3 = 最難題型」是把抽樣層(題型)誤讀成失敗面,**不成立**。真正
   系統性弱點是 lint:IIR / elevator 兩題功能全過,只死在 `%Warning-UNUSEDSIGNAL` /
   `%Warning-WIDTHEXPAND` 這類一行警告。
4. **後端配置面可解(AB3 1/1)**:floorplan 病態救援題,CLOSE 三閘 52s 全過 —
   **AB3 scaling(帳本 §4a 序 ①)獲得正面證據**。
5. **類比面單發不可解(AB4 0/2)**:ngspice 電氣閘需要「改 → 模擬 → 看 → 再改」
   迴圈;單發 SPICE 網表盲寫不可行 → AB4 scaling 前置 = agent 端**模擬迴圈**
   設計( runner 允許 agent 呼叫 ngspice)而非單純加題。
6. **題目品質回饋**(agent 回報,值得回饋上游/記錄):sorter spec 內部矛盾
   (文字遞增 vs 範例遞減)、nbit_swizzling 非 2 次方寬度的 ecc_out 未定義、
   退化寬度 PARITY_BITS 公式不足。

## 5. Runner 契約實測調參(SL5 正式化時照抄)

| 發現 | 數據 | 契約結論 |
|---|---|---|
| **長考本體 = output-token-max 溢出** | 原案 agent 死因明示「response exceeded output token maximum」(VGA,2.9h;encoder 三派同型)| stall ≠ 掛死;單題 wall 預算設 **45 分**(P50 ≈ 28 分)|
| 甦醒窗口 | 25–47 分(serial 23、mux 31、cache 30、barrel58 47)| 15 分 stall 不重派;**25–32 分零落檔才重派** |
| **nudged 一次寫好 = 100% 交付**(大生成量題除外)| encoder 三試 ✓、gcd45 三試 ✓(兩者前兩派全零);**例外:AB4 兩題 + VGA 共 6 派全死於 output-token-max** — 大起點網表(類比)或大型時序邏輯(VGA)的思考量必然爆量 | 重派必帶「一次寫好」指示;此類題另需 harness 級 token 上限/分節生成(§4.5)|
| 晚寫衝突 | 同題多派時晚醒者覆寫定稿檔(hebbian/nbit/hill/restoring/perf/gcd45/sync_serial);**最嚴重一件:gcd_0045 的第 3 派在「定稿重驗」後 68 分鐘才落盤(派工後 141 分),帳本因此誤記 FAIL/timeout** | 初版作法 = 收兵令 + settle = final-state 重驗,**不夠**:見 §7 — 改每嘗試獨立目錄 + DONE 收案 + 收案後全量重驗對帳 |
| token 成本 | 57 交付案中位 ~17 萬 token;最重 encoder 100 萬 / microcode 81 萬 | 滿 268 跑 = 數千萬 token 級;抽樣跑為主 |
| 隔離 | agent 全程未觸 private/(prompt 禁令 + 抽查)| 契約維持;正式化加 `check` gate 擴掃 run 產物 |

## 6. 證據指針

- 逐題帳:`_builds/probe/ledger.tsv`(task / wall / overall / class)
- 機判原文:`_builds/probe/results/<bench>/<task>/glm54-probe/<ts>/`
  (result.json + 各 verifier log)
- 選題:`_builds/probe/selection.tsv` + `select.py`(決定性;配額表在檔尾)
- agent↔派工對照:`_builds/probe/wave*_map.txt`(重派史全記錄)
- run-1 終態快照與零差對照:`_builds/probe/work_run1/`(以後改 `cp -Rp` 留 mtime)、
  `final_run{1,2,3}.tsv`(run2 ≡ run3:63/63)

## 7. 反思:子代理為何失敗(派工層死因帳;2026-12-16)

> **一句話**:不是模型全面失效 — 63 題有 37 題通過機判。派工層的混亂來自 **runner
> 自己的兩個協定錯誤**(把長考當掛死而盲重派、多寫入者共用同一個 `solution/`),
> 加上一個 **模型上限 × 任務書的交互**(單次回覆輸出上限);任務層的失敗則主要是
> **量測協定的限制**(禁工具 + 單發 = 盲寫、零回饋)。

**派工層(84 派 / 63 題;證據 = `_builds/probe/wave*_map.txt` + `dispatch_*.start` +
work 檔 mtime vs 最終 verify 時間)**:

| 死因 | 規模 | 誰的責任 | 證據 | 修正(本輪落地)|
|---|---|---|---|---|
| **盲重派**:15 分鐘 stall 報告被當成掛死 | 3 派(wave1:encoder ×2、Serial_Line ×1)| runner | wave1_map 記 `hung-15min-nothing`;原案後來都醒來交付 | stall ≠ 死亡 |
| **重派後原案晚醒 → 多寫入者互撞** | 21 次重派裡至少 10 題同檔被輪流覆寫;3 題在「定稿重驗」後仍有寫入(gcd_0045 +67 分 → 判決翻盤;interrupt_controller +60、sync_lifo +42 → 判決不變)| runner | 終態快照 + 全量重驗才現形 | 每嘗試**獨立目錄**(`a2/solution/`)+ `DONE` 標記收案 + 收案後全量重驗對帳 |
| **output-token-max 無聲死** | 6 派零產出(VGA ×3、ahuja ×2、analog mux ×1);另 encoder / gcd_0045 前二派在重派當下零產出,但**最後都有交付**(= 零產出 ≠ 死亡)| 模型上限 × 任務書 | 終止通知一行 `response exceeded output token maximum`;死前不落檔 | 任務書改**先落盤再完美**(開工先寫可編譯第一版)+ 每次回覆只做一件事 + 大檔分段 |
| 正常交付 | 其餘 | — | — | — |

**任務層(26 FAIL)** — 失敗面(首個 FAIL verifier)拆解:

| 失敗面 | 題數 | 性質 | 回饋能不能救 |
|---|---|---|---|
| lint 警告(功能模擬已過)| 2(IIR_filter、elevator_control)| 一行 `%Warning-UNUSEDSIGNAL` / `WIDTHEXPAND` | 一分鐘 |
| 編譯錯誤 | 2(cont_adder_0042、dot_product_0005)| `syntax error` / `explicit cast` | 一分鐘 |
| cocotb2 功能斷言 | 19 | 真正的設計錯誤(盲寫)| 看 TB 訊息可否定位 |
| 類比電氣閘(AB4 mux)| 1 | 需要「改→模擬→看」迴圈 | 單靠文字回饋有限 |
| 無產出 | 2(vga、ahuja)| = 上面第三種死因 | 先求有 |
| timeout | 0(gcd_0045 更正後為 PASS)| — | — |

結論:**單發分數量的是「盲寫」,不是「設計」**。至少 4 題的失敗與設計能力無關,
只是沒人告訴 agent 錯在哪 — 所以 agent-in-loop 的第一個變因是回饋通道
(`ab.py feedback` + `run --rounds`,[agent-benchmarks.md](agent-benchmarks.md) §4.6),
而不是換模型或加題。

## 8. 回饋重試實測(feedback-1 / feedback-2;2026-12-16)

> **一句話**:同模型、同題面,把「零回饋單發」換成「一輪回饋重試」,
> 63 題面 **37 → 48 / 63**(+11);第二輪再 +1(→ **49 / 63**)。增益幾乎全部來自
> **第一輪拿到 TB 失敗訊息後的重寫**;「對既有檔做定點小修」的第二輪 5 題 =
> 1 題過(lint)、1 題修回可編譯、3 題只複製底稿。`harness-error` 全程 0。

### 8.1 協定(分數標籤 `feedback-1 / assert / 1 輪`;與單發 `comparable: no`)

- **對象**:§7 的 26 個 FAIL 題(CVDP 24 + AB4 2),每題**只派 1 次**
  (`subagent-glm54`,GLM-5.4,thoughtLevel max),pilot 3 題 + 4 波。
- **任務書** = 單發版 + 四件:① `work/feedback.md`(`ab.py feedback --level assert`:
  verifier 判定行、測例名稱與通過數、TB 失敗訊息、交付檔編譯/lint 診斷;**不含**
  TB 原始碼 / traceback / 私有識別字 — selftest 第 6 斷言守邊界);② 上一輪交付
  `work/prev/`;③ **先落盤再完美**(第一個動作 = 把底稿寫進 `solution/`)、每回覆
  只做一件事、工具呼叫 ≤12;④ 完成落 `DONE`。**禁工具不變**。
- **runner 協定 v2**(§5 修訂版):每嘗試獨立目錄 `a2/solution/`;stall 回報不動作;
  `DONE` 落檔即快照收案(`cp -Rp` → 對快照 verify);45 分預算到期仍無 `DONE` =
  快照收案並標「快照」;之後晚到 `DONE` / 90 分硬停 → 重收覆蓋;全部收完對合併
  終態做全量重驗對帳(§8.5)。
- **第二輪**(`feedback-2`,只給「失敗面有變化」的題):回饋 = 該題第一輪最新
  verify 的 `feedback-r2.md`,底稿 = 第一輪終態,寫 `a3/solution/`。

### 8.2 第一輪結果(26 題)

| 題目 | 單發(run-1)| 回饋重試(feedback-1)| 備註 |
|---|---|---|---|
| IIR_filter_0019 | FAIL / tb-fail | **PASS** | lint 一行 |
| Serial_Line_Converter_0011 | FAIL / tb-fail | **PASS** | |
| cache_lru_0019 | FAIL / tb-fail | **PASS** | 45 分預算後(59 分)|
| configurable_digital_low_pass_filter_0004 | FAIL / tb-fail | **PASS** | |
| digital_stopwatch_0001 | FAIL / tb-fail | **PASS** | |
| dot_product_0005 | FAIL / compile-error | **PASS** | 編譯一行 |
| elevator_control_0033 | FAIL / tb-fail | **PASS** | lint 一行 |
| fibonacci_series_0001 | FAIL / tb-fail | **PASS** | |
| icache_controller_0001 | FAIL / tb-fail | **PASS** | 45 分預算後(91 分收案)|
| neuromorphic_array_0001 | FAIL / tb-fail | **PASS** | |
| ttc_lite_0001 | FAIL / tb-fail | **PASS** | 45 分預算後(80 分)|
| 64b66b_encoder_0022 | FAIL / tb-fail(11/13)| FAIL / 功能 **13/13**,synth 面積閘(cells −1.95%,需 −20%)| 失敗面推進 |
| cont_adder_0042 | FAIL / compile-error | FAIL / 功能 **4/4**,lint 2 警告 | 失敗面推進 |
| vga_controller_0026 | FAIL / validity(零產出)| FAIL / 功能 **1/1**,synth 面積閘(cells −32.8%,需 −49%)| 失敗面推進 |
| ahuja-pvt(AB4)| FAIL / validity(零產出)| FAIL / 可模擬,**4/8** 檢查過(增益 71.5 dB、UGB 15.8 MHz 達標;重載相位裕度、follower offset 52.6 mV 未達)| 失敗面推進 |
| String_to_ASCII_0001 | FAIL / tb-fail(0/1)| FAIL / tb-fail(0/1)| 同面 |
| axi_stream_upscale_0001 | FAIL / tb-fail(0/1)| FAIL / tb-fail(0/1)| 同面 |
| digital_stopwatch_0012 | FAIL / tb-fail(0/1)| FAIL / tb-fail(0/1)| 同面;TB 不印期望/實際值 |
| hebbian_rule_0012 | FAIL / tb-fail(0/1)| FAIL / tb-fail(0/1)| 同面 |
| interrupt_controller_0014 | FAIL / tb-fail(0/1)| FAIL / tb-fail(0/1)| 同面 |
| microcode_sequencer_0001 | FAIL / tb-fail(0/1)| FAIL / tb-fail(0/1)| 同面 |
| simple_spi_0001 | FAIL / tb-fail(0/1)| FAIL / tb-fail(0/1)| 同面;runner 提示誤讀回饋 |
| static_branch_predict_0001 | FAIL / tb-fail(0/1)| FAIL / tb-fail(0/1)| 同面;agent 自行補上 spec Interface 段漏列的 `register_addr_i` 埠 |
| wb2ahb_0001 | FAIL / tb-fail(0/1)| FAIL / tb-fail(0/1)| 同面 |
| perf_counters_0001 | FAIL / tb-fail(1/2)| FAIL / compile-error(`CNT_W'd1` 參數當位寬,iverilog 語法錯)| **退步**:禁工具下盲改後落 `DONE` |
| analog mux(AB4)| FAIL / tb-fail(1/5)| FAIL / tb-fail(1/5,byte-identical)| 同面:只複製底稿即停 |

- 單發 PASS 未重試 37 題;**FAIL→PASS 11**;失敗面推進 4;同面 11(含退步 1);無產出 0。
- **總分:37 → 48 / 63(58.7% → 76.2%)**;CVDP 60 題 **36 → 47 / 60**;AB3 1/1;AB4 0/2。
- **兩個口徑**:45 分預算內收得到的是 **45 / 63**(8 個翻轉在 24–44 分);另 3 個
  翻轉在 59 / 80 / 91 分才到(cache_lru、ttc_lite、icache)— 硬停上限(90 分)
  決定終態 48 / 63。預算寬緊會差 3 題,**分數必須連預算一起標**。

### 8.3 第二輪(feedback-2;5 題)

| 題 | 第一輪後 | 第二輪結果 |
|---|---|---|
| cont_adder_0042 | 功能 4/4,lint 2 警告 | **PASS**(兩個警告修淨,功能不退)|
| perf_counters_0001 | 編譯錯(第 75 行)| 語法錯一行修掉(`CNT_W'd1` → `1'b1`)→ 回到功能 1/2,assert 訊息這次含期望/實際值(`Counter value 00011001, expected 1 …`);38 分 DONE |
| 64b66b_encoder_0022 | 功能 13/13,synth 面積閘 | **零進展**:只複製底稿,40 分鐘未動(45 分停)|
| analog mux | 與 run-1 同 | **零進展**:只複製底稿(46 分停)|
| vga_controller_0026 | 功能 1/1,synth 面積閘 | **零進展**:只複製底稿(45 分停)|

### 8.4 失敗面拆解 — 回饋救得了什麼

| 單發失敗面 | 題數 | 一輪回饋後 | 判讀 |
|---|---|---|---|
| lint 警告(功能已過)| 2 | **2 → PASS** | 一行 lint 診斷 = 一輪修好 |
| 編譯錯誤 | 2 | dot_product → PASS;cont_adder → 功能過,第二輪 → PASS | 編譯/lint 診斷是最便宜的回饋 |
| cocotb2 功能斷言 | 19 | **8 → PASS**;1 → 功能過、撞下一道閘(encoder);1 退步成編譯錯;9 停原面 | 看 TB 訊息可定位的就修得好;訊息不含期望/實際值(或規格本身有缺)的就卡住 |
| 類比電氣閘(AB4 mux)| 1 | 0 | 量化文字回饋不足以改類比電路 — 需要「改→模擬→看」迴圈 |
| 無產出 | 2(vga、ahuja)| 2 → 有交付並推進(vga 功能過;ahuja 4/8)| **先落盤再完美**有效 |

### 8.5 成本與收案對帳

- **派工**:第一輪 26 派(22 題落 `DONE`;4 題由 runner 停 = 2 題快照已 PASS 後
  不再動、1 題底稿 83 分未動、1 題只複製底稿)+ 第二輪 5 派 = **31 派 / 26 題**
  (run-1 是 84 派 / 63 題);
  **多寫入者互撞 0、判決翻盤 0、盲重派 0**。
- **token**(第一輪 22 派有數):合計 **10.8M**,中位 **38.5 萬**/派,最大 170 萬
  (pilot 無收斂上限);**工具呼叫** 中位 7(上限 12;pilot 三派無上限,實測 15 / 36,
  另一派 87 分未收斂);
  **牆鐘** 中位 62 分/派、最長 94 分。
- **收案對帳**(全部派工終止後,22:25):合併終態(`_builds/probe/work_fb/`,每題取
  最新嘗試)全量重驗 63 題 = **49 PASS / 14 FAIL**;與逐題收案帳(`ledger_fb.tsv`
  每題最新一列;未重試 37 題對 run-1 終態)**零差** — 快照後晚寫 0、判決翻盤 0
  (`final_fb.tsv`)。樣本面五桶:單發 pass 37 / tb-fail 22 /
  compile-error 2 / validity 2 → 終態 **pass 49 / tb-fail 14 / 其餘 0**(14 個 tb-fail =
  cocotb2 功能 10 + cid007-synth 2 + ngspice 2)。

### 8.6 判讀與教訓

1. **增益來源 = 回饋把「盲寫」變「有依據的改」**:11 個翻轉全在第一輪;其中 8 個
   是拿到 TB 失敗訊息後重寫就過、3 個是一行 lint / 編譯診斷。單發 37 → 48 這段
   差距量的是協定,不是模型。
2. **預算 45 分太緊**:3 個翻轉在 59–91 分才到。`DONE` 比完成通知早 0–17 分
   (中位 ~4 分)— 收案觸發用 `DONE`,預算建議放寬到 60–75 分並以硬停 90 分收。
3. **第二輪形態不同**:lint / 編譯定點修(cont_adder、perf_counters)一輪完成;synth
   面積閘與類比量化閘的回饋只有數字、沒有「哪裡耗面積 / 為什麼串音不夠」的診斷 →
   代理長考不落筆(encoder、vga、mux 三題 45 分都只複製底稿)。這兩類面需要**開放工具迴圈**
   (yosys 逐模組面積 / ngspice 重跑)= 下一個變因。
4. **回饋通道邊界**(本輪發現,候選 SL2 重審題):digital_stopwatch_0012 的 TB 只印
   `test_timer failed`(多組態各一行,無期望/實際值);static_branch_predict 的
   規格 Interface 段漏列 `register_addr_i`(只在波形出現,TB 以名稱存取),且例題
   與標準 B-type 解碼不一致(agent 回報)。
5. **禁工具 = 盲改**:perf_counters 把功能 1/2 改成編譯不過還落 `DONE`;第二輪
   拿到編譯診斷才修回。一輪回饋 ≠ 保證進步,退步要如實記。
6. **runner 提示不可解讀回饋**:simple_spi 的提示把 `10000` 說成 16(§7 續篇,
   pitfalls「LLM 子代理派工」節)— 提示只逐字引用回饋行。
7. **大生成量題**:「先求有骨架」讓 run-1 五派零產出的 VGA / ahuja 都有交付
   (VGA 功能過;ahuja 4/8)— 任務書比 nudge 有效。

### 8.7 證據指針

- 逐題收案帳:`_builds/probe/ledger_fb.tsv`(task / attempt / 收案時間 / overall /
  class / metrics / DONE 或快照);派工用量:`fb_dispatch_usage.tsv`;派工波次:
  `fb_wave_map.txt`
- 每嘗試工作目錄:`_builds/probe/fb/<task>/{work,a2,a3}/`(`final/solution` = 收案
  快照,`verify-<att>.log`);機判原文:`_builds/probe/results_fb/`
- 結算腳本(runner 端):`fb_table.py`(前後對照)、`fb_tests.py`(測例通過數)、
  `fb_final.py`(預算內/終態兩口徑 + 成本)、`fb_merge.sh` + `verify_all.sh`
  (合併終態全量重驗)

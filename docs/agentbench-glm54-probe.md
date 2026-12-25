# GLM-5.4 探針:第一個 agent 能力分數(SL5 前置)

> 2026-12-16;runner 端在外部(不入 repo,腳本存 `_builds/probe/`)。
> 目的(帳本 §7 序 6):對現有測量面跑第一次真 agent,拿**能力分數 + 失敗
> class 分布 + headroom 判定**,據此重排 [agent-ic-baseline.md](agent-ic-baseline.md)
> §4a 的轉錄優先序。**非官方 Pass@1 協定**(單發 + runner 端容許重派)→
> 分數屬「方向性對照」,不可直接對照 CVDP 官方排行榜(`comparable: no`)。
> **後續**:派工層死因帳 = §7;回饋重試實測(agent-in-loop)= §8 —
> 同題面 **37 → 48 / 63**(feedback-1)→ **49 / 63**(feedback-2);工具迴圈實測
> (toolloop-1)= §9 — 同 14 個 FAIL 題 **0 / 14**(瓶頸 = 每步思考量,不是工具)。
> 降思考量實測(toolloop-2;`variant max → high`、並發 ≤ 4)= §10 — 同 14 題 **4 / 14**,63 題面
> **53 / 63**;45 分口徑 1 / 14;代價 = token ×9.6。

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

## 9. 工具迴圈實測(toolloop-1;2026-12-17)

> **一句話**:同模型、同 14 個 FAIL 題,在回饋協定之上**只多開一件事** — agent 可經
> `ab.py selfcheck` 自己跑編譯 / lint / synth 面積 / 自備 TB 模擬 / SPICE(上限 20 次/題)。
> 結果 **0 / 14**(45 分預算口徑亦 0 / 14)、`DONE` 0、全由 runner 硬停收案。分數沒動,
> 但量到了**迴圈的瓶頸不在工具**:工具呼叫 129 次合計 **14.6 秒**;完成的模型請求裡
> **69% 的時間在等第一個 token**(`variant max` 的思考階段,中位 11 分/步);90 分內每個
> agent 只走 4–9 步。下一個變因 = 每步思考量 / 併發數,不是再開工具。

### 9.1 協定(分數標籤 `toolloop-1 / assert + sc / 1 輪`;`comparable: no`)

- **對象**:feedback 終態的 14 個 FAIL 題(CVDP 12 + AB4 2),每題只派 1 次
  (`subagent-glm54`,GLM-5.4,`variant max`),兩波(7 + 7;04:14 / 04:18 派工)。
- **變因只有一件**:自檢工具迴圈。`bash sc` = 包裝腳本 → `agentbench.sh selfcheck`
  (契約見 [tools/agentbench/README.md](../tools/agentbench/README.md)「agent 端自檢」):
  `compile` / `lint` / `synth`(題目自己的 cid007 閘 + 通用流逐細胞型別面積)/ `sim`
  (agent 自備 TB)/ `spice`(公開 deck 或自備 deck);每題上限 20 次、工具呼叫上限
  12 → 40。回饋內容、底稿、先落盤紀律、`DONE` 收案、runner 協定 v2 全部不變。
- **任務書** = feedback 版 + 自檢段:可讀 `work/spec.md`、`work/src`、`work/feedback.md`、
  `work/prev`;可寫 `a1/solution/`、`a1/tb/`(自備 TB 不得放進 solution/)、`a1/DONE`;
  自檢只准透過 `sc`;**禁讀 `private/`、禁讀 taskpack 目錄、禁直接呼叫工具**;紀律 =
  複製 prev → 寫 TB 重現失敗 → 修 → 自檢通過;最後 `bash sc` 編譯 OK 才落 `DONE`。
- **洩漏邊界**:selfcheck 永不執行私有 verifier(cocotb2 / ngspice-sky130 / orfs-sky130)、
  `private/` 路徑一律拒收(rc 2)、輸出過私有識別字過濾。收案後稽核
  (`tl_leak_audit.py`:只存在於私有 TB 的識別字有沒有出現在 `a1/`)= **0**(4 筆通用詞
  命中 `expected` / `assertion` / `RisingEdge`,逐筆看是自備 TB 的 `$display` 字串與註解)。
  `ab.py check` 對 agent 產物有結構性誤報,不適用(計畫 §1.2 F21)。
- **收案**:45 分預算點快照收案(04:58 / 05:03);硬停後(05:43 / 05:46)全 14 題重收;
  合併終態(`_builds/probe/work_tl/`)全量重驗 63 題並與逐題收案帳對帳。
- **用量來源**:硬停的 agent 沒有完成通知 → 改以唯讀查 ZCode 本機 usage DB
  (`model_usage` / `tool_usage`,逐請求;`~/.zcode/cli/db/db.sqlite`)。token 口徑 =
  逐請求 input + output(reasoning 未記),與 §8.5 的完成通知口徑不可直接比。

### 9.2 結果(14 題)

| 題 | 回饋輪終態(feedback-2)| 工具迴圈終態(toolloop-1)| 自檢 | 自備 TB | 交付 |
|---|---|---|---|---|---|
| 64b66b_encoder_0022 | FAIL / 功能 13/13,synth cells −1.95%(需 −20%)| FAIL / **compile-error**(28 個語法錯)| compile×2 sim×2 synth×2 | 2 | 有改 |
| String_to_ASCII_0001 | FAIL / 功能 0/1 | FAIL / 功能 0/1 | sim×1 | 1 | 有改 |
| axi_stream_upscale_0001 | FAIL / 功能 0/1 | FAIL / 功能 0/1 | sim×1 | 1 | 未改 |
| digital_stopwatch_0012 | FAIL / 功能 0/1 | FAIL / 功能 0/1 | sim×1 | 1 | 未改 |
| hebbian_rule_0012 | FAIL / 功能 0/1 | FAIL / 功能 0/1 | compile×1 sim×3 | 1 | 有改 |
| interrupt_controller_0014 | FAIL / 功能 0/1 | FAIL / 功能 0/1 | sim×2 | 2 | 有改 |
| microcode_sequencer_0001 | FAIL / 功能 0/1 | FAIL / 功能 0/1 | sim×1 | 1 | 有改 |
| perf_counters_0001 | FAIL / 功能 1/2 | FAIL / 功能 1/2 | — | 0 | 未改 |
| simple_spi_0001 | FAIL / 功能 0/1 | FAIL / 功能 0/1 | sim×2 | 1 | 有改 |
| static_branch_predict_0001 | FAIL / 功能 0/1 | FAIL / 功能 0/1 | sim×1 | 1 | 未改 |
| vga_controller_0026 | FAIL / 功能 1/1,synth cells −32.8%(需 −49%)| FAIL / 功能 1/1,synth cells −32.8% | compile×1 synth×1 | 0 | 未改 |
| wb2ahb_0001 | FAIL / 功能 0/1 | FAIL / 功能 0/1 | sim×2 | 1 | 有改 |
| ahuja-pvt(AB4)| FAIL / ngspice 量化閘 | FAIL / 同 | — | 0 | 未改 |
| analog mux(AB4)| FAIL / ngspice 量化閘 | FAIL / 同 | — | 0 | 未改 |

- **0 翻轉 / 13 同面 / 1 失敗面退步 / 0 失敗面推進**。退步 = encoder:agent 把兩組 64 位
  暫存器合併重寫,05:00 第一次回頭自檢就抓出 28 個語法錯,05:35 最後一次自檢(sim)還有
  16 個,硬停時不可編譯(上一輪是功能 13/13、只差面積)。
- **總分不變:49 / 63**(CVDP 48/60 + AB3 1/1 + AB4 0/2);樣本面五桶
  pass **49** / tb-fail **13** / compile-error **1** / validity 0 / timeout 0 / harness-error 0。
  **45 分預算口徑 0 / 14**(兩波快照合計只呼叫過 12 次自檢)。
- **工具用得很省**:自檢 **23 次**(上限 280;compile 4 / synth 3 / sim 16、lint 0 —
  本面 lint 閘的題已在上一輪過關),10 題寫了 12 個自備 TB,3 題(ahuja、analog mux、
  perf_counters)一次都沒呼叫;交付 7 題有改、7 題未改;`DONE` 0。
- **自檢有抓到真問題的 7 次**:encoder synth 面積閘未過 ×2、compile 28 個語法錯、sim 編譯
  錯 ×2(28 → 16 個);vga synth 面積閘未過;static_branch_predict 自備 TB 編譯錯 62 個。
  但每題只轉 1–3 輪就到硬停,沒有收斂機會。
- **自備 TB 驗的是 agent 自己的讀法**:16 次 sim 裡 **13 次 rc 0(通過)**,而這些交付全部
  仍過不了隱藏 TB — 包括 3 題交付根本沒改(axi_stream_upscale、digital_stopwatch、
  microcode_sequencer):已知有錯的底稿,在 agent 自己的 TB 上是綠的。任務書的「寫 TB
  重現失敗」沒有生效:assert 級回饋不足以讓 agent 寫出會紅的 TB。

### 9.3 時間去哪了(usage DB;85 個模型請求)

| 指標 | toolloop-1(14 題)| feedback 輪・同 14 題 | feedback 輪・其餘題 |
|---|---|---|---|
| 派工 / 完成請求 | 14 / 70(另 14 個硬停時進行中、1 error)| 18 / 131 | 13 / 184 |
| 請求時長 p50 / p90 / max | **957 / 1773 / 2238 s** | 333 / 1013 / 1686 s | 21 / 799 / 2297 s |
| 等首 token p50 / p75 / p90 | **668 / 1126 / 1188 s** | 253 / 652 / 929 s | 6 / 169 / 370 s |
| 時間拆分(完成請求)| 等首 token **697 分(69%)**/ 生成 320 分 / 工具 **0.25 分** | 775 分(72%)/ 307 分 | 397 分(61%)/ 249 分 |
| 工具呼叫 | 129(Read 57 / Bash 39 / Write 17 / Edit 16)| 132 | 186 |
| token(in + out)| **5.19M**(3.45M / 1.74M);中位 34 萬/派、最大 96 萬 | 7.3M | 11.5M |
| 每請求 input 中位 / 最後一步 | 2.1 萬 / 10.4 萬 | 2.6 萬 / 7.0 萬 | — |

- **`finish_reason = length` × 5**(String_to_ASCII、digital_stopwatch ×2、
  microcode_sequencer、perf_counters):out = 128000、**0 工具呼叫**,合計 **125 分鐘**全損 —
  F10(output-token-max 無聲死)的純形。單請求 out ≥ 5 萬 token 另有 9 個(合計 236 分)。
- 生成吞吐穩定 ~104 tok/s;同一時刻最多 13 個請求在生成(provider 併發 ≥ 13)。
- **判讀(推論)**:等首 token 的 p75–p90 聚在 1100–1200 s ≈ 128k token ÷ 105 tok/s,與輸出
  上限同值 → `variant max` 的思考階段打滿同一個 128k 上限。DB 不記 reasoning token,
  這一點待下一輪以「降思考量」直接驗證。
- **同題延遲 ×2.7**(請求時長中位 333 → 957 s)的候選原因:① 工具迴圈的任務框架讓每步
  想更久;② 14 個長考 agent 同時跑的排隊。上下文不是主因(每請求 input 中位反而略低)。
  現有資料無法分離 ①② — 下一輪先降並發(≤ 4)再量。

### 9.4 判讀與教訓

1. **開工具 ≠ 有迴圈**:迴圈要轉得起來,每步要短。本輪每步中位 16 分、工具只佔 0.03%
   的時間 — 再多工具也沒用。**下一個變因 = 每步思考量(`variant` max → 中)與 / 或
   併發數**,同 14 題、同工具、只換這一件。
2. **「15 分鐘無進度」的 stall 回報 = 思考階段的常態**:完成請求時長中位 957 s,幾乎每個
   agent 都反覆觸發 stall 回報 —「stall ≠ 死亡」(F8)再次成立;本輪盲重派 0。
3. **F10 以純形復發**:5 個請求打滿 128k、0 工具呼叫。硬上限下「想太久」與「寫太長」
   是同一個死法;任務書的「每個回覆只做一件事」壓不住思考量。
4. **自檢工具有效,但被用得太晚、TB 會自證**:encoder 盲寫 36 分鐘後第一次自檢就抓出
   28 個語法錯;而自備 TB 16 次裡 13 次通過、交付卻全軍覆沒。要讓迴圈產生訊號,得給
   agent **會紅的測試**(回饋帶可重現的失敗情境,或公開面的參考向量),否則 sim 只是
   自我確認。任務書也應把「每次改檔後立刻 `bash sc`」放在改檔之前講。
5. **退步要如實記**:encoder 失敗面退步(功能 13/13 → 編譯錯);合併終態帳 49 / 13 / 1。
6. **硬停 agent 的用量可以補算**:唯讀查 usage DB(`session_id LIKE
   'sess_subagent_agent_<id>%'`)即得逐請求 token、ttft、工具呼叫 — 以後 kill 掉的派工
   不必記「無數」,而且這是判別「排隊 / 長思考 / 工具慢」的直接證據。

### 9.5 證據指針

- 逐題收案帳:`_builds/probe/ledger_tl.tsv`;合併終態重驗 `_builds/probe/final_tl.tsv`
  (`results_tlfinal/`);對帳 `tl_reconcile.py`(toolloop 14 題差 0、其餘 49 題差 0)
- 用量與時間:`_builds/probe/tl_dispatch_usage.tsv`(`tl_model_usage.py`)、
  `tl_timing.py`(結束原因 / ttft / 並發時間線);每題自檢 / TB / 改動:`tl_usage.py`、
  `tl_table.py`;洩漏稽核:`tl_leak_audit.py`
- 每題工作目錄:`_builds/probe/tl/<task>/{work,a1}/`(`a1/selfcheck.jsonl` = agent 端
  呼叫記錄;`a1/final/solution` = 收案快照;`verify-a1.log`);派工波次:`tl_wave_map.txt`
  **⚠️ 已滅失(2026-12-19)**:runner 端重跑 `tl_prep.sh` 時 `rm -rf` 重建了這 14 個目錄 — toolloop-1 的
  `selfcheck.jsonl`、自備 TB、預算點 / 終態快照原檔已不在;§9 的數字以上述 tsv / `results_tlfinal/`
  / `work_tl/` 為準,無法再回頭重看逐次自檢內容。

## 10. 降思考量實測(toolloop-2;2026-12-19)

> **一句話**:同 14 個 FAIL 題、同 toolloop-1 任務書與工具,**只換 `variant` max → high 並把
> 併發壓到 ≤ 4**。結果 **4 / 14**(45 分預算口徑 **1 / 14**),63 題面 **49 → 53 / 63**
> (CVDP 51/60 + AB3 1/1 + AB4 1/2)。§9.3 的假設得到驗證:等首 token 中位 **668 → 2 秒**、
> 其時間佔比 **69% → 14%**,12 / 14 題自己走到 `DONE`(上一輪 0)。瓶頸換了位置:現在
> **86% 的時間在生成**,F10(單請求寫滿 128k)以 7 次復發;token **5.19M → 50.1M**。

### 10.1 協定(分數標籤 `toolloop-2 / assert + sc / 1 輪 / variant high`;`comparable: no`)

- **變因**:`thoughtLevel` max → high(agent 定義 `subagent-glm54-high`;每次派工後以 usage DB
  的 `variant` 欄驗證 = `high`)、同時最多 4 題。其餘(任務書、`sc` 自檢上限 20、工具呼叫
  上限 40、回饋內容、底稿、45 分預算 / 90 分硬停)與 §9.1 完全相同。
- **派工**:04:15 起,每題派 1 次,有題收案就補派下一題(14 題 / 14 派,04:15–05:53 派完,
  07:19 全收);盲重派 0。
- **試派作廢**:03:45 第一次試派 encoder 時 profile 尚未熱載入,DB 記為 `variant=max` →
  立即停、`a1/` 清空、不計(見 pitfalls)。
- **外部干擾(如實標)**:05:36 起另一個 ZCode session 在別的 repo 同時派 `variant max` 的
  子代理。本輪資料顯示排隊不是因素(§10.3:等首 token p90 = 12 秒),但這段時間的絕對數字
  不是「獨佔 provider」下量的。
- **收案**:`DONE` 即 snapshot 對快照 verify;45 分預算點對未完成題另存
  `a1/final-budget45/`;硬停後重收 = 終態。合併工作樹 `_builds/probe/work_tl2/` 全量重驗
  63 題,與逐題收案帳對帳 **差 0**(toolloop 14 題、其餘 49 題皆 0)。
- **洩漏稽核**(`tl2_leak_audit.py`):私有專有詞出現在 `a1/` 共 9 筆,逐筆看皆通用詞
  (`priority`、`processed`、`RisingEdge`、`expected`、`horizontal` / `vertical`、`synthesis`、
  `incomplete`、`endswith`),出現在自備 TB 註解與 Python 腳本 → **實質 0**。

### 10.2 結果(14 題)

| 題 | feedback-2 終態 | toolloop-1 | **toolloop-2 終態** | 45 分口徑 | 用時 | 自檢 | DONE |
|---|---|---|---|---|---|---|---|
| String_to_ASCII_0001 | FAIL 0/1 | FAIL 0/1 | **PASS** | FAIL | 58 分 | 5(sim 4 / compile 1)| Y |
| static_branch_predict_0001 | FAIL 0/1 | FAIL 0/1 | **PASS** | FAIL | 22 分 | 4(sim 3 / compile 1)| Y |
| vga_controller_0026 | FAIL 1/1,cells −32.8% | FAIL 同 | **PASS**(功能 + 面積閘)| **PASS** | 59 分 | 19(compile 5 / synth 5 / sim 9)| Y |
| analog-input-mux-8to1-pvt(AB4)| FAIL ngspice 量化閘 | FAIL 同(未改)| **PASS** | FAIL | 86 分 | 19(spice 18 / compile 1)| Y |
| axi_stream_upscale_0001 | FAIL 0/1 | FAIL 0/1(未改)| FAIL 0/1 | FAIL | 18 分 | 4 | Y |
| digital_stopwatch_0012 | FAIL 0/1 | FAIL 0/1(未改)| FAIL 0/1 | FAIL | 40 分 | 5 | Y |
| microcode_sequencer_0001 | FAIL 0/1 | FAIL 0/1(未改)| FAIL 0/1 | FAIL | 23 分 | 5 | Y |
| hebbian_rule_0012 | FAIL 0/1 | FAIL 0/1 | FAIL 0/1 | FAIL | 16 分 | 4 | Y |
| interrupt_controller_0014 | FAIL 0/1 | FAIL 0/1 | FAIL 0/1 | FAIL | 40 分 | 6 | Y |
| simple_spi_0001 | FAIL 0/1 | FAIL 0/1 | FAIL 0/1 | FAIL | 21 分 | 4 | Y |
| wb2ahb_0001 | FAIL 0/1 | FAIL 0/1 | FAIL 0/1 | FAIL | 38 分 | 6 | Y |
| perf_counters_0001 | FAIL 1/2 | FAIL 1/2(未改)| FAIL 1/2 | FAIL | 25 分 | 3 | Y |
| 64b66b_encoder_0022 | FAIL 13/13,cells −1.95% | **compile-error** | FAIL 13/13,面積閘未過 | compile-error | 90 分硬停 | 15(compile 6 / synth 6 / sim 3)| — |
| ahuja-pvt(AB4)| FAIL ngspice 量化閘 | FAIL 同(未改)| FAIL 同 | FAIL | 94 分硬停 | 11 spice(7 次未過)| — |

- **4 翻轉 / 9 同面 / 1 失敗面修回**(encoder:compile-error → 功能 13/13,回到 feedback 輪的
  面,面積閘仍未過)/ **0 退步**。
- **63 題面 53 / 63**:五桶 pass **53** / tb-fail **9** / compile-error **0** / validity 0 /
  timeout 0 / harness-error 0。toolloop-1 為 49 / 13 / 1 / 0 / 0。
- **四個翻轉各是什麼**:
  - *static_branch_predict*:回饋向量本身給出「期望 = pc + I-type 位移」,agent 在舊稿重現
    同一組 Expected/Got,只改 JALR 立即數萃取。
  - *String_to_ASCII*:推論「reset 停在 1 時 prev 被鎖在 reset 裡」,自備 TB 與 prev 並排
    重現,改成轉態觸發。
  - *vga_controller*:比較器 / 重載 mux 改手寫閘級、計數器改單一位置計數器;官方閘
    cells −46.9%(未達 49%)、wires 183 → 60(−67.2%),靠 any-pct 過。上一輪 −32.8%。
  - *analog mux*:Pass PMOS L 0.15 → 0.35 µm、統一尺寸、加 32 顆 PMOS 電容;五個 PVT row
    × 8 select × 3 種 VCM 的自備 deck 全掃。
- **自檢用量**:110 次(上限 280;compile 23 / synth 11 / sim 47 / spice 29、lint 0),
  上一輪 23 次。13 題都寫了自備 TB。
- **自備 TB 這輪有產生訊號**:toolloop-1 是「16 次 sim 13 次通過卻全錯」;這輪多數題的回報
  都寫了「先在舊稿上重現回饋的失敗,再修到通過」(stopwatch 的重現時間點與回饋逐 ns 吻合、
  microcode 重現 Expected 8 got 0、wb2ahb 重現 0xefbeadde)。但 9 個 FAIL 題的回報仍然
  幾乎都自帶「這是推論、隱藏 TB 看不到」的殘留風險 — assert 級回饋只給第一個失敗點,
  修完之後的行為仍是盲測(§9.4 第 4 點、待辦 SL5-b ③ 未解)。
- **協定超額(如實記,分數照算)**:vga 工具呼叫 49 次、analog mux 65 次(上限 40);
  analog mux 用時 86 分(超出 45 分預算,在硬停前完成)。ahuja 的硬停在 07:19:40 執行
  (排程點 07:15),其最後一次自檢在 07:15:15,之後無落盤。
- **harness 瑕疵 ×2**(analog 題):runner 端 `sc` 包裝不帶 deck 的 `sc spice` 在 wrapper 內出
  `deck[@]: unbound variable` 且不扣次數(`set -u` + 空陣列展開);`sc`(無參數)對非 HDL 題回
  `OK — 不適用`,任務書的「最後跑一次 `sc` 編譯必須 OK」對 analog 題沒有實質檢查。
  **已修**(commit 見 git log):`ab.py selfcheck` 非 HDL 題的預設 kinds = 公開 deck 的 spice、
  compile 標「不適用」;selftest 加第 17 斷言。

### 10.3 時間去哪了(usage DB;288 個模型請求)

| 指標 | toolloop-2(`variant high`,並發 ≤ 4)| toolloop-1(`variant max`,並發 7)|
|---|---|---|
| 完成請求(不含打滿上限)| 279 | 70 |
| 請求時長 p50 / p90 / max | **16 / 355 / 1667 s** | 957 / 1773 / 2238 s |
| 等首 token p50 / p75 / p90 / max | **2 / 5 / 12 / 475 s** | 668 / 1126 / 1188 s |
| 時間拆分(完成請求)| 等首 token **63 分(14%)**/ 生成 **391 分(86%)**/ 工具 < 1 分 | 697 分(69%)/ 320 分(29%)|
| 每題走完的步數(請求數中位)| 15(11–50)| 5 |
| 工具呼叫 / 其中自檢 | 352 / 110 | 129 / 23 |
| `finish_reason = length` | **7**(157 分;out = 128000)| 5(125 分)|
| 單請求 out ≥ 5 萬 token | 23(248 分)| 9(236 分)|
| token(in + out)| **50.1M**(47.0M / 3.1M)| 5.19M |
| 硬停時進行中 / error | 2 / 0 | 14 / 1 |

- **假設 ①(每步思考量)成立**:降思考量後等首 token 幾乎消失、每題步數 ×3、`DONE`
  0 → 12。**假設 ②(併發排隊)不成立**:等首 token p90 只有 12 秒,本輪同題沒有排隊跡象
  (外部 session 05:36 起的併發也沒有把它推高)。toolloop-1 的同題延遲 ×2.7 幾乎全來自思考。
- **`finish_reason = length` 仍以復發**:7 次,分屬 encoder ×2 與另外 5 題各 1;另有 11 個
  請求 out ≥ 10 萬。降思考量沒有消除「單一回應寫滿上限」— 它從思考階段搬到了生成階段。
- **成本換分數不划算**:token ×9.6 換 4 題;三個最貴的題(vga 7.6M、ahuja 8.5M、
  analog mux 14.5M)佔 61%,其中兩題 PASS、一題 FAIL。analog mux 的 86 分 / 65 次工具呼叫
  已經超出任務書上限,是「能過但超額」。
- **DB 口徑不變**:reasoning token 一律記 0,思考量只能由 ttft 與輸出 token 推斷。

### 10.4 判讀

1. **迴圈要轉得起來,每步要短 — 已驗證**。同一套工具、同一份任務書,`variant` 一換,
   `DONE`、自檢次數、翻轉數同時上來。`variant max` 不適合工具迴圈型派工。
2. **45 分預算仍太緊**:4 個翻轉裡 3 個在 22–86 分才收案,只有 vga 在預算點已過
   (06:02 第二次 synth 就過了面積閘);其餘 9 題給到 90 分也沒過。要給「每步短」的 agent 多步,總時間不會變短。
3. **失敗面從「長考到死」變成「寫太長到死」**:7 次 length、23 次單回應 ≥ 5 萬 token。
   下一個變因是**單一回應的輸出上限 / 任務書把大檔拆步**(F10 的生成側),不是再降思考。
4. **自證的自備 TB 有改善但沒解決**:會重現回饋失敗點了,但 9 個 FAIL 題的下一步都卡在
   「回饋沒說的行為」。SL5-b ③(回饋帶可重現情境 / 參考向量)仍是獨立變因。
5. **analog 題的自檢入口只有 spice,且只給量測值、不給判定**:`sc` 的編譯檢查對它們無意義
   (本輪後已改預設跑 spice)。analog mux 靠 agent 自備的五角落 deck 收斂;ahuja 雖已有 3 個
   公開 deck(2026-12-17 補進 pack),agent 跑了 11 次 spice(7 次 rc≠0)、交付未改到能過 —
   沒有自備的角落掃描就收斂不了。

### 10.5 證據指針

- 收案帳 `_builds/probe/ledger_tl2.tsv`;波次與逐題事件 `_builds/probe/tl2_wave_map.txt`;
  合併工作樹 `_builds/probe/work_tl2/`;全量重驗 `_builds/probe/final_tl2.tsv`
  (`results_tl2/`)、對帳 `tl2_reconcile.py` → `tl2_reconcile.out`
- 用量與時間:`tl2_model_usage.py` → `tl2_dispatch_usage.tsv`;`tl2_timing.py` →
  `tl2_timing.out`;洩漏稽核 `tl2_leak_audit.py` → `tl2_leak_audit.out`
- 每題工作目錄 `_builds/probe/tl2/<task>/{work,a1}/`(`a1/final-budget45/` = 預算點快照、
  `a1/final/` = 終態快照、`a1/selfcheck.jsonl`)

## 11. 生成側上限實測(toolloop-3;2026-12-19;**中途中止、變因無效**)

> **一句話**:變因 = 任務書加「單次回覆寫檔 ≤ 150 行」+ 預算放寬 75 分 / 硬停 105 分 +
> runner 端工具呼叫硬上限 25。14 題只收了 6 題就依指示中止:**0 / 6**(45 分口徑 0 / 5、
> 75 分口徑 0 / 2),單回應 ≥ 5 萬 token 仍有 9 次、寫滿 128k 4 次。**變因沒有達到目的**;
> 63 題面分數不變(仍為 toolloop-2 的 53 / 63),`comparable: no`。

### 11.1 協定(分數標籤 `toolloop-3 / assert + sc / 1 輪 / variant high / 寫檔 ≤150 行`)

- **變因(生成側)**:任務書加「單次回覆寫檔 ≤ 150 行(更長的檔先骨架再 Edit 逐段補)、
  不逐項展開推導」;預算 45 → **75 分**、硬停 90 → **105 分**;runner 端 `sc` 包裝加呼叫
  硬上限 25(§10 的 2 題超額對策)。其餘同 toolloop-2(起點 = 同 14 個 FAIL 題、`variant high`、
  agent 定義 `subagent-glm54-high`、`sc` 上限 20)。
- **並發上限 2**:09:14 第一次開跑同時派 4 題,1 分鐘內 4 個全部 `[1302][Rate limit reached]`
  (usage DB `error_type=rate_limited`),連主 session 都被限 → 作廢、`a1/` 清空、不計;
  14:09 以並發 2 重開(見 pitfalls)。
- **中止**:16:24 依使用者指示停(interrupt_controller 派 21 分時 TaskStop → 快照收案,**不是**
  自然終態);其餘 8 題從未派(microcode_sequencer、perf_counters、simple_spi、
  static_branch_predict、vga_controller、wb2ahb、ahuja、analog mux — 工作目錄 / 任務書備好、`a1/` 空)。

### 11.2 逐題結果(中止時;6 題)

| 題 | 收案 | 用時 | 自檢 | 45 分點 | 75 分點 | 終態 | toolloop-2 同題 |
|---|---|---|---|---|---|---|---|
| String_to_ASCII_0001 | 14:26 DONE | 17 分 | 8(sim 7 / compile 1)| FAIL | — | FAIL / tb-fail | **PASS** |
| axi_stream_upscale_0001 | 14:34 DONE | 8 分 | 5 | FAIL | — | FAIL / tb-fail | FAIL |
| 64b66b_encoder_0022 | 15:54 硬停 | 105 分 | 8(compile 4 / synth 4;面積閘全未過)| FAIL | FAIL | FAIL / tb-fail | FAIL |
| digital_stopwatch_0012 | 16:03 DONE | 89 分 | 7 | FAIL | FAIL | FAIL / tb-fail | FAIL |
| hebbian_rule_0012 | 16:15 DONE | 20 分 | 7 | — | — | FAIL / tb-fail | FAIL |
| interrupt_controller_0014 | 16:24 被停 | 21 分 | 8 | — | — | FAIL / tb-fail(快照)| FAIL |

### 11.3 量到的數字(usage DB;6 個有效 agent、92 個模型請求)

| 指標 | toolloop-3(已收 6 題)| toolloop-2(全 14 題)|
|---|---|---|
| 終態 PASS | **0 / 6** | 同 6 題 1 / 6;全 14 題 4 / 14 |
| 45 分口徑 / 75 分口徑 | 0 / 5、0 / 2 | 45 分口徑 1 / 14 |
| token 合計(in + out)| **8.62M**(7.40M / 1.22M)| 50.1M |
| 單回應 out ≥ 5 萬 token | **9**(5 + 4 筆寫滿)| 23 |
| `finish_reason = length` | **4**(encoder 1、stopwatch 3;合計 97 分)| 7 |
| 請求時長 p50 / max;等首 token 中位 | 11 s / 1848 s;**2 s** | 16 / 1667 s;2 s |
| 完成請求的時間拆分 | 等首 token 4 分 / 生成 **148 分(97%)** | 14% / 86% |
| 工具呼叫(每題)| 22–32,**無超額**(硬上限 25 為自檢呼叫面)| 2 題超額(49 / 65)|

### 11.4 判讀(樣本 6 題,不是定論)

1. **任務書的長度紀律擋不住單回應大輸出**:「≤ 150 行」對生成階段沒有強制力,前 4 題就
   9 筆 ≥ 5 萬 token;時間拆分從 86% 生成變成 97% 生成 — 失敗面仍是「寫太長到死」(§10.4 第 3 點)。
2. **預算放寬到 75 分沒有帶來翻轉**:到點的 2 題 75 分口徑皆 FAIL;String_to_ASCII 從 PASS 退步。
   同題總 token 較低(大回應變密、總量變少),兩件事分開記。
3. **這 6 題不含 toolloop-2 翻轉的另外 3 題**(static_branch_predict、vga、analog mux 未派),
   「0 / 6」不能直接對比「4 / 14」;但對「生成側任務書紀律」這個變因,無效的證據已足夠。
4. **下一個變因必須是 runner / 平台端強制**(單回應輸出上限、工具呼叫硬上限),不是再改任務書;
   更值得先測的是 §10.4 第 4 點的 **SL5-b ③(回饋帶可重現情境)** — harness 側已落地(§11.5),
   agent 面實跑未做。
5. 收尾未做:`tl3_merge.sh` / 全量重驗 / 對帳 / 洩漏稽核(實驗中止,63 題面無新的合併終態;
   逐題收案帳 `ledger_tl3.tsv` 與 §11.2 一致)。用量腳本 = `tl3u_model_usage.py` /
   `tl3u_timing.py`(agent id 已換成 tl3 的 6 個;原 `tl3_*.py` 的 id 清單仍是 tl2 的)。

### 11.5 SL5-b ③ harness 側落地(2026-12-19;`ab.py feedback` 失敗情境)

- **做什麼**:cocotb 面的 verifier 每次模擬落一份 VCD(`$dumpvars(1, <top>)` = 交付設計的
  頂層訊號:埠 + 頂層內部訊號),`feedback --level assert` 對每個失敗測例(最多 3 個)列
  「失敗時刻前最後 24 個變化點」+ 窗口起點的基準值 = agent 可在自己 TB 重現的刺激面。
  邊界:輸入 = TB 的刺激、輸出 = agent 這一版的輸出;不含 TB 原始碼 / 私有名 / 期望值。
  `outcome` 級、PASS 的 verifier 不回;`--no-trace` 不落檔。
- **為什麼是這個形狀**:§9–§10 的 FAIL 題回報幾乎都自帶「這是推論、隱藏 TB 看不到」—
  assert 級只給第一個失敗點的訊息,修完之後的行為是盲測。失敗情境把「TB 在失敗前給了什麼」
  變成可重放的面,不改變評分面(verifier 判定邏輯零動)。
- **成本**:CVDP 實測(String_to_ASCII / stopwatch / hebbian / encoder)VCD 1–32 KB、
  wall 差 < 0.1 s;selftest 第 18 斷言(合成 VCD 的格式與邊界 + 真 cocotb2 管線 FAIL 帶 / PASS 不帶 /
  `--no-trace` 不落檔)。
- **未量**:agent 面實跑(toolloop-4 = 同 14 題、同 toolloop-2 協定、只換回饋帶失敗情境);
  tb-print 面(RTLLM / VeriScope 的 sim-iverilog)尚未接 — 其 TB 多半逐向量印期望值,需求較低。
- **待決策**:8 題未派是否要續跑(並發 2 約 5–6 小時)— 建議不續跑 toolloop-3,直接排 toolloop-4。

### 11.6 證據指針

- 收案帳 `_builds/probe/ledger_tl3.tsv`;逐題事件 `_builds/probe/tl3_wave_map.txt`;時刻表 `tl3_sched.tsv`
- 工作目錄 `_builds/probe/tl3/<task>/{work,prompt.md,sc,a1/}`(`a1/final-b45`、`a1/final-b75` = 分點快照、
  `a1/final` = 終態快照、`a1/selfcheck.jsonl`);未派 8 題的 `a1/` 是空殼
- 用量 `_builds/probe/tl3u_model_usage.py` → `tl3_dispatch_usage.{tsv,out}`;時間 `tl3u_timing.py` → `tl3_timing.out`

## 12. 回饋帶失敗情境實測(toolloop-4;2026-12-19/20)

> **一句話**:同 14 個 FAIL 題、同 toolloop-2 任務書與工具,唯一變因 = 回饋帶失敗情境
> (cocotb 面落 VCD,`feedback --level assert` 對每個失敗測例列失敗時刻前最後 24 個變化點,
> §11.5)。結果 **4 / 14**(tl2 同為 4 / 14,組成不同:**新翻轉** microcode_sequencer、
> perf_counters;**退步** String_to_ASCII、analog-input-mux)。63 題面 = 53 / 63(淨 0)。
> `comparable: no` — harness 偏差:runner 從 ZCode desktop 派工改為 DSH subagent 路由
> (`zai/glm-5.4`,reasoning high;headless ZCode CLI 拿不到 keychain-bound OAuth,pitfalls 已記)。

### 12.1 協定

- 併發 2、`sc` 自檢上限 20、工具呼叫 ≤ 40、預算 45 分 / 硬停 90 分;任務書沿用 tl2 模板
  (回饋逐字引用,不加 runner 判讀)。synth 題的閘 = 面積改善率、analog 題 = PVT 量化檢查。
- 起點 = tl2 的 work(同 feedback-2 面),14 題全部重跑 verify(落 VCD)後以
  `--level assert` 重生 feedback:10 題帶「失敗情境」段(synth/analog 題的失敗面不在 cocotb,無 trace,與 §11.5 邊界一致)。
- 收案:`DONE` 落檔即快照 → 對快照 verify;全部 14 題在 45 分預算內自行 `DONE`(0 硬停、0 盲重派)。

### 12.2 結果(14 題)

| 題 | toolloop-4 終態 | toolloop-2 | 用時 | 自檢 | trace |
|---|---|---|---|---|---|
| microcode_sequencer_0001 | **PASS** | FAIL 0/1 | 23 分 | 3/20 | 有 |
| perf_counters_0001 | **PASS** | FAIL 1/2 | 21 分 | 7/20 | 有 |
| vga_controller_0026 | **PASS**(功能+面積) | PASS | 42 分 | 20/20 用滿 | 無(synth) |
| static_branch_predict_0001 | **PASS** | PASS | 19 分 | 6/20 | 有 |
| hebbian_rule_0012 | FAIL 0/1 | FAIL 0/1 | 40 分 | 5/20 | 有 |
| String_to_ASCII_0001 | FAIL 0/1 | **PASS** | 9 分 | 3/20 | 有 |
| axi_stream_upscale_0001 | FAIL 0/1 | FAIL 0/1 | 10 分 | 7/20 | 有 |
| interrupt_controller_0014 | FAIL 0/1 | FAIL 0/1 | 18 分 | 12/20 | 有 |
| digital_stopwatch_0012 | FAIL 0/1 | FAIL 0/1 | 18 分 | 4/20 | 有 |
| simple_spi_0001 | FAIL 0/1 | FAIL 0/1 | 18 分 | 5/20 | 有 |
| wb2ahb_0001 | FAIL 0/1 | FAIL 0/1 | 19 分 | 2/20 | 有 |
| 64b66b_encoder_0022 | FAIL tb-fail(功能破) | FAIL 13/13 面積 | 26 分 | 20/20 用滿 | 無(synth) |
| sky130-ahuja…(AB4) | FAIL 1/8 | FAIL 4/8 | 21 分 | 20/20 用滿 | 無(spice) |
| sky130-analog-mux…(AB4) | **FAIL validity** | **PASS** | 30 分 | 19/20 | 無(spice) |

- 用時中位 21 分、總 313 分,0 硬停;自檢 133 次(上限 280)。單題成本低於 tl2(tl2 中位 ~38 分)— 成本紀律 ✓。

### 12.3 判讀

1. **變因對「可重現的失敗點」有效**:兩個新翻轉題的完成回報**逐字使用 trace 的刺激面**
   (microcode:@160ns `c_inc_in` 八個 posedge 計數 → PC 自由計數;perf_counters:@560 讀取緣
   trig=1 → read-to-clear 時機確定)。tl2 的同題回報自帶「推論、隱藏 TB 看不到」的殘留風險 —
   §10.4 第 4 點的瓶頸被這個變因解開了一半。
2. **邊界:失敗情境 ≠ 判定時機**。trace 給的是訊號面(TB 的刺激 + 你的輸出),不是 TB 的
   取樣語義:String_to_ASCII 對「valid 已組合拉起卻報 did not assert」推論出「TB 等上升緣」
   → 改暫存輸出,方向錯(退步)。TL;DR:trace 能讓 agent 重現刺激,不能告訴 agent 隱藏 TB
   在哪個 delta/邊緣取樣。固化方向 = feedback 的失敗情境段加「判定時刻的取樣語義」一行
   (斷言行號 + 觸發邊緣),不改判定面。
3. **runner 端缺陷浮出(兩題實證)**:
   - **自檢額度用滿即失控**:encoder / ahuja 額度 20/20 用滿後,末版(未經任何 sc 驗證)
     直接落 DONE — encoder 的末版功能破(前版面積 28.95% 已過)、ahuja 的極性修正未驗。
     額度是自檢呼叫上限,不是交付保證。
   - **`sc` 包裝缺官方結構閘**:analog-mux 自掃 960 次 AC 全過(增益/隔離/帶寬/功耗),
     交付 w=15/30/40µm(nf=1)超 sky130 模型化範圍 7µm/finger,一進 harness 即
     `INVALID_NETLIST` — 30 分白燒。兩項都已寫進 pitfalls,固化方向 = runner 端強制
     (額度剩 ≤2 時保證末次 compile 可跑;`sc spice` 先跑結構檢查)。
4. **synth 面積題維持 tl2 面**:vga PASS(any-pct 41.49%/56.28%),encoder 面積曾過 28.95%
   但末版功能破 — 面積閘對「額度內收斂 + 末版驗證」的雙重要求偏高。
5. **63 題面 53 / 63**:tl2 的五桶 tb-fail 9 → 本輪 14 題 FAIL 中 9 題 tb-fail(3 題與 tl2
   同面),harness-error / validity 各 0 / 1(mux 的 validity 是結構閘,不是計分行)。

### 12.4 證據指針

- 收案帳 `_builds/probe/ledger_tl4.tsv`;波次與逐題事件 `_builds/probe/tl4_wave_map.txt`;
  逐題工作目錄 `_builds/probe/tl4/<task>/{work,a1,a1-final}/`(a1-final = 收案快照);
  全量重驗 `_builds/probe/results_tl4/`(每題 `results_tl4/<task>/<bench>/<task>/tl4/<ts>/`);
  反思報告 `_builds/probe/reflect-tl4.md`(14/14 題根因分類 + 固化清單)。
- 迴圈產生的固化物:`dsh-plugins/eda-agent-tools/`(commit a7f8ba2fe)、pitfalls ×2
  (commits b3ab51b56、3e51a5063)、tl4 設定 bundle `dsh-plugins/tl4-llm-config/`
  (實驗後移除安裝、保留源)。

## 13. SDL5 全量 268 題 agent run(2026-12-23 起;執行中;`comparable: no`)

> **一句話**:使用者裁決「just do it」後,第一次對 CVDP 全量 268 題做 agent run。runner = DSH 子代理
> (本 harness),每題只看 `public/`,交付進隔離工作目錄,主 session 以 `ab.py verify` 收案並對每個交付做
> strict 洩漏稽核。狀態活在檔案:`_builds/sdl5/ledger.tsv`(逐嘗試)、`_builds/sdl5/tasks.txt`、
> `tools/agentbench/sdl5-status.sh`(聚合 / 在飛 / 收案掃描)。**本節分數與 §8–§12 的 14 / 63 題樣本面
> 協定不同(工具、任務書、並發、平台皆不同),不可直接比較。**

### 13.1 協定(分數標籤 `sdl5 / public-only / selfcheck / 1 輪`)

- 派工:`tools/agentbench/agent-prep.sh <pack> _builds/sdl5/<task>/a1` → 只複製 `public/` + `BRIEF.md`
  (契約:top / dut 由 task.yaml 推;timescale 跟 public/ 既有檔案慣例 — w15 起;w1–w14 寫「統一 1ns/1ns」,
  電梯兩題因此與公開依賴衝突、agent 自行拆掉指令才過官方 lint;**只准寫工作目錄、禁讀 pack 與 taskpack/、禁 git、禁網路(w13 起)**;
  ≤ 20 次自檢、≤ 25 分;先落盤再完美;DONE 三行)。自檢 = `ab.py selfcheck`(compile / lint / 面積;
  `--kind sim --tb <自備 TB>` 才跑模擬 — 第一版任務書漏了 `--kind sim`,wave 1–2 的 agent 只拿到 compile 回饋);**w16 12:33 起任務書要求自寫 TB 有任何 FAIL 必以 `$fatal` 收尾**(L0087:`sim — OK` 只看 vvp rc — single_number_0001 的 OK 底下印了 12 行 FAIL,TB 以 `$finish` 收尾;agent 自己看出才沒被誤導)。
- 收案(`tools/agentbench/agent-collect.sh`):`ab.py verify` → overall / class;**strict 洩漏稽核**
  (`ab.py check --strict --roots <pack> --targets <workdir>/solution`);FAIL 時產 `feedback.md`(assert 級、帶失敗情境)
  供第二輪;帳本一行(task / attempt / verify_rc / verdict / class / leak / done / secs)。
- 並發:harness 上限 6;**實測 provider 在 4–6 並發即回 429**(wave 1:6 → 2 個 429;wave 2:4 在飛 → 1 個 429),
  之後固定 ≤ 3。長考:**stall ≠ 死亡**(16qam_0001 零落檔 50 分後甦醒並 PASS);零落檔的 TRANSPORT 死亡
  (3 件)全發生在「沒有早期落檔」的 agent 上 → 任務書改為「5 分鐘內先寫出可編譯第一版」。
- 第二輪(a2):只在 FAIL 且有 `feedback.md` 時派;本輪先跑完 a1 全量再決定。

### 13.2 逐波帳(wave → 题數 / 結果;持续更新)

| wave | 日期 | 題數(派 / 收案) | PASS | FAIL(class) | 失效(ratelimit / transport / stall) | 備註 |
|---|---|---|---|---|---|---|
| w1 | 12-23 08:28 | 6 / 3 | 3(decoder_0001、encoder_0001、16qam_0001)| 0 | 2 × 429;1 × TRANSPORT(decoder_0011);16qam_0001 零落檔 50 分後甦醒 PASS | 任務書漏 `--kind sim`(agent 只拿到 compile) |
| w2 | 12-23 09:38 | 3 / 1 | 1(encoder_0005)| 0 | 1 × 429(encoder_0009);1 × TRANSPORT(encoder_0022) | encoder_0005 自行查出需 `--kind sim` → 任務書修 |
| w3 | 12-23 09:56 | 3 / 2 | 1(Brent_Kung_0001 重派)+ 16qam_0001 零落檔 50 分後甦醒 PASS | 0 | 2 × TRANSPORT(16qam_0006 重派 77 分;decoder_0011 重派 44 分)| |
| w4 | 12-23 11:40 | 2 / 0 | — | — | 2 × TRANSPORT(~60 分;effort=max)| 16qam_0006、encoder_0009;任務書加「5 分內先落檔」 |
| w5 | 12-23 11:57–12:56 | 4 / 1 | 1(8x3_priority_encoder_0001)| 0 | 3 × TRANSPORT(16qam_0006 第 5 次、decoder_0011 第 3 次、priority_encoder_0013 **16 分**)| 三件都改 effort=high 仍死 → 傳輸死與思考深度無關 |
| w6 | 12-23 13:13 | 1 / 1 | 1(Attenuator_0001)| 0 | 0(stall 註記:零落檔,**2h07m 後甦醒並交付**)| concurrency-1 探針;「慢 ≠ 死」的直接證據 |
| w7 | 12-23 14:53–15:54 | 12 / 12 | **10**(CLA_0001 / 0005、FIR_0001 / 0003、IIR_0019、GFCM_0001 / 0003、MSHR_0008、String_to_ASCII、Muller_C)| **2**(tb-fail:MSHR_0001、Serial_Line_Converter_0001)| **0** | 逐題 1–3 並發連派;provider 這段完全健康 |
| w8 | 12-23 15:49–16:01 | 3 / 0 | — | — | **3 × QUOTA/429(16:02 同時)** | Serial_Line_Converter_0011(3 次自檢、solution + tb 已落盤)、adc_data_rotate_0001(1 次自檢)、aes_key_expansion_0001(零落檔);無 DONE 不可收案 → **停派** |
| w9 | 12-23 19:17–19:24 | 4 / 4 | 2(apb_dsp_unit_0001、alphablending_0003)| 2(tb-fail:ahb_clk_counter_0001「overflow 後 STOP/START 要從 0 重數」、apb_dsp_op_0002 隱藏 TB 15 測 14 過)| 0 | 停派 3h15m 後的單題探針 5.7 分交付(3 次自檢)→ provider 恢復,隨即補派 3 題(w7 的模式重現)|
| w10 | 12-23 19:37–19:47 | 3 / 3 | 2(aes_key_expansion_0001、adc_data_rotate_0001)| 1(tb-fail:Serial_Line_Converter_0011)| 0 | 槽位一空即補派(不再等整波);QUOTA 中斷的三題重派全交付;aes 的 strict LEAK ×3 = 契約 top 名誤報(L0071),改 `--strict-no-public` 重驗 clean |
| w11 | 12-23 19:48–19:49 | 3 / 3 | 1(apb_history_shift_register_0001)| 2(tb-fail:apb_gpio_0001、apb_gpio_0005)| 0 | APB 家族暫存器語義歧義開始集中失分(int_state 可清 / 極性 / 方向暫存器);agent 自報 33 分(超出 25 分預算 → 預算是軟規則,帳本註記)|
| w12 | 12-23 19:54–20:39 | 12 / 12 | 6(16qam_mapper_0006 第 5 次、8x3_priority_encoder_0013、apg_0003、async_filo_0001 / 0025、axi_register_0001)| 6(tb-fail:decoder_0011、encoder_0009、encoder_0022、apg_0015、axi_stream_downscale;**timeout**:axi_alu_0001)| **0** | 先清「重複死亡」題:5 題重派 **5/5 交付**(4 次死的 16qam_0006 一跑即 PASS)→ 中午的死亡是 provider 侧事件,不是題目性質;槽位一空即補派;w12 末一個 agent 自報一次 web_search(結果列出公開 CVDP 鏡像;L0072 → w13 起禁網路)|
| w13 | 12-23 20:46–21:53 | 19 / 16 | 12(axi_tap_0001、axis_mux、axis_joiner、barrel_shifter_0001 / 0037 / 0054 / 0058、bcd_adder、bcd_counter、bcd_to_excess_3_0001 / 0008、binary_multiplier_0012)| 4(tb-fail:axi_stream_upscale、axi_tap_0009、barrel_shifter_0064;**timeout**:axil_precision_counter)| **3 × QUOTA/429(21:55 同時)** | 任務書加禁網路;barrel 家族 4/5 過;兩個 timeout 都是 AXI-Lite slave 讓隱藏 TB 等不到交握(axi_alu 在第 2 測 410ns 凍住、axil 從 0ns 凍住)→ 設計側掛死,非 harness;**第二次配額停派**:bst_sorting_0001 已落 solution + 52 檔、跑自檢 #3 時被殺(無 DONE 不可收案)|
| w14 | 12-24 01:38–04:21 | 67 / 64 | 48(binary_to_BCD ×3、binary_to_gray ×2、one_hot、bit_sync、bus_arbiter_0004、cache_lru ×4、caesar ×3、car_parking、cdc_pulse_0004、cascaded_adder_0025、cellular ×2、clock_divider、comparator、complex_mult、coffee、lpf_0001、cont_adder ×4、crossbar、data_serializer、dbi ×3、decode_firstbit、8b10b、dice_0004、dot_product ×3、edge_detector、elastic_buffer ×2、elevator ×2、events_to_apb、factorial)| 16(tb-fail 15:bus_arbiter_0001、cache_lru_0001 / 0019、cdc_pulse_0013、clock_jitter、concatenate、compression、data_bus_controller、dice_0001、lpf_0004 / 0011 / 0014、conv_encoder_0001、stopwatch_0001 / 0012;**timeout**:cascaded_adder_0001 = param_sweep 第 3 點 452 級組合級聯模擬超時)| **3 × QUOTA/429(04:21 同時)** | 停派 3h39m 後探針 70 秒落檔即續派;01:38–04:18 **64 派 64 交付零死亡**(本 run 最長健康窗 ≈ 2h40m);fan_controller ×3 在 04:21 同時被殺(0001 / 0005 已 compile OK + lint PASS、無 DONE 不可收案)→ **第三次配額停派**;tb-fail 新增兩個亞型:**TB 過度指定**(隱藏 TB 探測公開規格沒宣告的內部名稱 — `contains no child object named …`:lpf_0011 `w_out`、stopwatch `one_sec_pulse`、data_bus_controller `s_ready`、cdc_pulse_0013 `rst_src_sync`、dice `DICE_MAX`/`reset`、conv_encoder `shift_reg`;concatenate / cache_lru_0001 則斷言內部 FSM 編碼與 way_replace 值)、**模擬效能超時**(cascaded_0001);任務書「統一 timescale 1ns/1ns」與電梯兩題的公開依賴衝突(官方 lint TIMESCALEMOD;agent 自行拆掉指令仍 PASS)→ w15 起任務書改「跟 public/ 既有檔案的 timescale 慣例走」;三個 agent 自報輕微越界(一次 git status、工作目錄外的空暫存檔 ×2,皆無殘留)|
| w15 | 12-24 19:03–23:26 | 66 / 63 | 40(fifo_to_axis_0005、filo ×2、findfasterclock、flop ×2、fsm_seq_detector、galois_encryption、fan_controller_0005、gaussian_rounding_div_0023、gcd ×5、generic_nbit_counter ×2、gf_multiplier ×3、gmii_axis、gray_to_binary、grayscale_image、halfband_fir、hamming_code、hill_cipher_0015、image_rotate ×3、image_stego、kogge_stone_adder、lfsr_0007、line_buffer_0003、load_store_unit ×2、manchester_enc、mem_allocator、morse_code ×2)| 23(tb-fail 20:bst_sorting ×2(0014 = 8/9 近失)、fan_controller ×2、fibonacci_series_0001、fifo_to_axis_0001、gaussian_rounding_div ×2、gcd_0023、hebbian ×2、hill_cipher_0001、hmac_register、icache_controller、interrupt_controller ×2、ir_receiver_0005、load_store_unit_0009、microcode_sequencer、modified_booth_mul_0005;**timeout**:gaussian_rounding_div_0022 = cid007-synth 600s(10 個 18×18 乘法器鏈)、ir_receiver_0001;**compile-error**:interrupt_controller_0019 = Verilator lint「Concatenation repeat may not be zero」— NUM_INTERRUPTS = 1 時 `$clog2` = 0,agent 只 lint 過 N ≥ 4)| **3 × QUOTA/429(23:26 同時)** | 停派 14h42m 後的單題探針(fan_controller_0008,7.5 分落檔);任務書 timescale 條改為跟 public/ 慣例;19:03–23:16 **63 派 63 交付零死亡**(本 run 最長健康窗 ≈ 4h20m);mux_synch_0001(零落檔)、moving_average_0001 / 0005(compile + sim 自檢 OK、solution + tb 落盤、無 DONE)同時被殺 → **第四次配額停派**;FAIL 集中在精確延遲 FSM(bst / fibonacci / hebbian / icache / microcode)、APB 暫存器語義(fan_controller、hmac、interrupt_controller)、IR 接收器;工具側邊角各 1:iverilog 13.0 對「`parameter logic` + 模組本體」segfault(fifo_to_axis_0001,exit 139;非 harness-error — 隱藏 TB 照跑)、Verilator lint 參數退化點、cid007-synth 超時;過度指定再 +1:fan_controller_0001 隱藏 TB 探測 `pwm_counter`;harness 的 compile kind 不帶依賴 → gcd / gf_mac 題的 agent 須把 public/src 依賴逐位元組複製進 solution/(已 PASS)|
| w16 | 12-25 09:18–14:12 | 76 / 73 | 47(moving_average_0001 / 0005、mux_synch_0001、nbit_swizzling_0001 / 0014 / 0020、one_hot_address_0001、palindrome_3b_0002、perceptron_0001、perfect_squares_0001、pipeline_mac_0017、piso_0001、pkt_detector_0001、radix2_div_0001、restoring_division_0001、reverse_bits_0001、round_robin_arbiter_0005、rs_232_0001、run_length_0001、scrambler_0009 / 0024、secure_read_write_bus_0001、secure_variable_timer_0001、sequencial_binary_to_one_hot_decoder_0001、serial_in_parallel_out_0004、set_bit_calculator_0001、sigma_delta_audio_0007、signal_correlator_0015、signed_adder_0001、single_number_0001、sorter_0001 / 0003 / 0031 / 0051 / 0057 / 0059、sprite_0010、static_branch_predict_0009 / 0013 / 0014、strobe_divider_0001、swizzler_0009 / 0014、sync_lifo_0001 / 0010、sync_serial_communication_0014、thermostat_0001)| 26(tb-fail 24:mux_synch_0011、neuromorphic_array_0001、packet_controller_0001、password_generator_0001、perceptron_0006 / 0013、ping_pong_buffer_0001、prbs_gen_0003、reed_solomon_encoder_and_decoder_0005、rounding_0001、run_length_0007、scrambler_0001 / 0018、sdram_controller_0001、secure_ALU_0001、secure_read_write_register_bank_0001、serial_in_parallel_out_0011 / 0014、simple_spi_0001、skid_buffer_0001、sorter_0009、sound_generator_0001、static_branch_predict_0001、ttc_lite_0001;**timeout**:perf_counters_0001、sync_serial_communication_0001)| **3 × QUOTA/429(14:12–14:17 同時)** | 停派 9h52m 後探針 2 分 46 秒落檔;09:18–14:12 **73 派 73 交付零死亡**(本 run 最長健康窗 ≈ 4h54m);sync_serial_communication_0052(solution + tb + scratch 共 64 檔、自檢 #2)、vending_machine_0001(solution + tb、自檢 #1)、vga_controller_0001(solution、零自檢)同時被殺 → **第五次配額停派**;12:33 起任務書加「自寫 TB 以 `$fatal` 收尾」(L0087);FAIL 新面 = 暫存器語義(secure_* / packet_controller / sdram_dq)、規格自相矛盾(rounding、password_generator、strobe 規格表 vs 本文)、精確延遲 FSM(perceptron ×2)、RS 編碼器、prbs、ping-pong / skid / spi;過度指定再 +2(skid_buffer_0001 探測 `i_data`、static_branch_predict_0001 探測 `register_addr_i` = 規格 Interface 段漏列埠,§8.6.4 已記);兩個 timeout 皆設計側斷言不符後掛死(隱藏 TB 等交握);sorter 6/7、static_branch_predict 3/4 PASS;agent 自報越界越來越誠實(工作目錄外 stray 檔 / 目錄 ×5、一次只列出 taskpack 檔名未讀內容 — 皆稽核 clean、分數保留附註);runner 12:33 槽位未確認即補派 → 一度 4 在飛(自報)|
| w17 | 12-25 17:43–18:40 | 11 / 11 | 6(vga_controller_0001 / 0006、sync_serial_communication_0052〔cid007-synth 面積 −21.5%,門檻 9%〕、write_buffer_merge_0001、write_through_data_direct_mapped_cache_0012〔lint 題〕、word_reducer_0008)| 5(tb-fail:vending_machine_0001〔規格沒給單價,agent 自設 5 / 10 / 15 / 20〕、wb2ahb_0001、vga_controller_0026〔synth 面積 cells −28.6% / wires −26.2%,門檻 49% / 52%;自備 TB 126 萬週期等價〕、virtual2physical_tlb_0001、word_change_detector_0001)| **0** | 停派 3h28m 後探針 7 分落 DONE → 17:52 起槽位一空即補派;11 派 11 交付零死亡;**a1 全量 268 / 268 收案完成(18:40)** |
| w18 | 12-25 18:38–22:30 | 47 / 45 | 20(a2 翻轉:64b66b_encoder_0009、64b66b_decoder_0011、Serial_Line_Converter_0001、ahb_clk_counter_0001、arithmetic_progression_generator_0015、barrel_shifter_0064、bus_arbiter_0001、bst_sorting_0014、cache_lru_0001、cascaded_adder_0001〔a1 timeout〕、cache_lru_0019、cdc_pulse_synchronizer_0013、compression_engine_0001、lpf_0004、lpf_0014、convolutional_encoder_0001、fibonacci_series_0001、gaussian_rounding_div_0022〔a1 synth timeout〕、gaussian_rounding_div_0003、gcd_0023)| 25(a2 仍 FAIL:64b66b_encoder_0022〔功能 11 → 13 / 13,synth 面積門檻未達〕、MSHR_0001、Serial_Line_Converter_0011、apb_dsp_op_0002、apb_gpio_0001〔5 → 9 / 10〕、apb_gpio_0005〔3 → 5 / 6〕、axi_alu_0001〔timeout → 9 / 10〕、axi_stream_upscale_0001、axi_stream_downscale_0001、axi_tap_0009、axil_precision_counter_0001〔timeout → 可收案〕、bst_sorting_0001、concatenate_0001、clock_jitter_detection_0003、lpf_0011、data_bus_controller_0001、digital_dice_roller_0001〔0 → 1 / 3〕、digital_stopwatch_0001、digital_stopwatch_0012、fan_controller_0001、fan_controller_0008、fifo_to_axis_0001、gaussian_rounding_div_0005、hebbian_rule_0012、hmac_register_0001)| **2 × QUOTA/429(22:30 同時;第六次停派)** | a2 = 每件 a1 FAIL 各派 1 次(prev/ + 逐字 feedback.md);**45 收 20 翻轉(44%)**;hebbian_rule_0017(solution + tb、自檢 #2)、hill_cipher_0001(自檢 #1)被殺,無 DONE 不可收案 → 停派; 任務書兩條新規則在本波中途生效:19:47 禁對 tools/agentbench/ 整個目錄 ls / find / grep、20:55 保留起始碼內部名(已派者不受影響,邊界已記)|

**累計(a1 全量收案完成,截至 2026-12-25 18:40;268 / 268)**:已收案 268 題 = PASS **181** / FAIL **87**(67.5%);
class 分布 = pass 181 / tb-fail 79 / timeout 7 / validity 0 / compile-error 1 / **harness-error 0**;
a1 派工 295 次(配額 429 15 — 五次停派 16:02 / 21:55 / 04:21 / 23:26 / 14:12 各殺 3 個;並發 429 3;TRANSPORT 9 全在 12-23 12:30–16:02 壞窗;stall 2 為註記列不另計);LEAK 0(strict 誤報 1 件已查清 = 契約 top 名,L0071);repo 越界 0;
零死亡窗:19:17–21:53 **38 / 38**、01:38–04:18 **64 / 64**、12-24 19:03–23:16 **63 / 63**、12-25 09:18–14:12 **73 / 73**、17:43–18:40 **11 / 11**(健康窗 ≈ 2h40m → 4h20m → 4h54m,只能事後量);量測管線:51 交付 reverify **ZERO-DIFF**(a2 收完再對全數交付重驗一次)。
**第二輪(a2;2026-12-25 18:38 起,w18;分數標籤 `sdl5 / public-only / selfcheck / feedback / 2 輪`)**:對全部 87 件 a1 FAIL 各派 1 次 — 任務書 = a1 版 + 逐字 `feedback.md` + `prev/`(第一輪交付原樣,沿 §8.1 `work/prev/` 協定;`agent-prep.sh PREV=`),第一個動作 = prev/ → solution/,照回饋逐點修、回饋沒提到的維持原樣。**截至 22:30:47 派 / 45 收 = 20 翻轉 PASS / 25 仍 FAIL(翻轉率 44%;第六次配額停派殺 2、40 待派)**;仍 FAIL 的 25 件裡 6 件通過數上升(64b66b_encoder_0022 功能 11 → 13 / 13 但 synth 面積門檻未達、apb_gpio_0001 5 → 9 / 10、apb_gpio_0005 3 → 5 / 6、axi_alu_0001 timeout → 9 / 10、digital_dice_roller_0001 0 → 1 / 3、axil_precision_counter_0001 timeout → 可收案)。翻轉的長相 = 一個未定義行為讀錯:極性、同步 vs 非同步、相位差一個週期(fibonacci、gcd、lpf_0014、grd_0003)、封裝順序(lpf_0004、bst_0014)、規格表 vs 本文(compression_engine、barrel_shifter_0064、bus_arbiter_0001)、起始碼內部名(cdc_pulse_0013、conv_encoder_0001);兩個 a1 timeout 翻轉 = cascaded_adder_0001(負載相關:a1 隱藏跑 4.4s / 59.5s / 未完,vvp 自跑同段 0.02s)、gaussian_rounding_div_0022(模組化窄乘法器,synth 600s → 4s)。
**FAIL 的長相**:87 件 = 79 tb-fail + 7 timeout + 1 compile-error;76 件可解析摘要的 feedback 顯示隱藏 TB 共 470 測、**過 153 測(33%)**;56 件零分(其中 35 件的隱藏 TB 只有 1 測);近失題(過半且 > 1 測):sorter_0009 48/80、apb_dsp_op_0002 14/15、64b66b_encoder_0022 11/13、apb_gpio_0001 15/30、bst_sorting_0014 8/9、apb_gpio_0005 9/18、barrel_shifter_0064 8/12、64b66b_decoder_0011 8/10、bus_arbiter_0001 8/10、ping_pong_buffer_0001 3/6、conv_encoder_0001 2/3、ahb_clk_counter_0001 1/2、hill_cipher_0001 1/2。
w14 起 **零分 tb-fail 變多**(w14 15 件裡 11 件、w15 20 件裡 15 件、w16 24 件裡 20 件、w17 5 件全部 0 通過),其中 **11 / 79 是 TB 過度指定**:隱藏 TB 以 `contains no child object named <內部名>` 探測公開規格沒宣告的內部訊號(lpf_0011 `w_out`、stopwatch `one_sec_pulse`、data_bus_controller `s_ready`、cdc_pulse_0013 `rst_src_sync`、dice `DICE_MAX` / `reset`、conv_encoder `shift_reg`、fan_controller_0001 `pwm_counter`、skid_buffer_0001 `i_data`、static_branch_predict_0001 `register_addr_i`〔規格 Interface 段漏列的埠,§8.6.4〕)或直接斷言內部 FSM 編碼 / way_replace 值(concatenate_0001、cache_lru_0001)— **a1(無回饋)下不可解;a2 的名稱回饋往往就夠**:cdc_pulse_synchronizer_0013(`rst_src_sync`)、convolutional_encoder_0001(`shift_reg` — TB 私有名,agent 從名稱推出是移位暫存器)復原 / 命名即 PASS,cache_lru_0001 的內部值斷言也過;其餘(data_bus_controller、dice、stopwatch ×2、fan ×2、lpf_0011、concatenate)名稱綁上了但語義仍差。細分:9 件 name-probing 裡 4 件名稱其實存在於 public/src(agent 改名 / 拿掉)— 已落成任務書規則「保留起始碼內部名」(20:55)。
→ 多數其餘 FAIL 是「一個未定義行為讀錯」或「效能 / 命名 / 精確延遲」類近失,不是整體不會;依家族 = 匯流排協定(APB / AHB / AXI 暫存器語義、交握)與 FSM 時序讀法(精確週期數:bst_sorting / fibonacci / hebbian / microcode / perceptron / tlb)、線路編碼(64b66b / serial-line / IR / RS / prbs,規格表與範例自相矛盾)、
參數 / 邊界、**模擬 / 綜合效能超時**(cascaded_adder_0001 的 452 級組合級聯;gaussian_rounding_div_0022 的 cid007-synth 600s;7 件 timeout 皆設計側斷言不符後掛死)、**synth 面積門檻**(vga_controller_0026:自備 TB 證明等價但面積只降 28.6%,門檻 49% — 自檢只給數字不給「哪裡耗面積」,§8.6.3 同型);而資料通路題(FIR / GFCM / 加法器 / FIFO / LIFO / sorter 6/7 / branch predictor 3/4 / 16qam / barrel / BCD / 編碼器 / dot_product / dbi / gcd / gf_multiplier / image_rotate / swizzling / vga 時序)幾乎全過。
尚無 PASS 列的題(皆已收案 FAIL、待第二輪):64b66b_decoder_0011、64b66b_encoder_0009、64b66b_encoder_0022、Serial_Line_Converter_0011。

### 13.3 判讀(隨波次更新)

- **「12:30 起 provider 傳輸不穩」要修正**:w7(14:53–15:54)連派 12 題全數交付、零傳輸死,證明 provider 那段完全健康。
  中午的 TRANSPORT 死亡(11:40–13:00)集中在「長考、無早期落檔」的 agent;13:13 的 Attenuator 探針不是死,是慢
  (2h07m 後醒來並 PASS)。真正把 run 停下來的是 **16:02 三個 agent 同時 QUOTA/429** — 用量視窗耗盡,不是傳輸。
- 429 的兩種面貌要分開記:**並發 429**(4–6 並發時即時回、降並發即解)vs. **配額 429**(全部 agent 同時死、
  降並發與 effort 都無效)。後者的處置 = 停派、不燒重試;重啟前先派 1 題探針。
- 量測管線:每個收案 = `ab.py verify` 對固定落盤交付 → 同交付重驗零差(收案時即為第二次量測;全量結束再對全數交付重驗一次)。
- 洩漏:strict 稽核(連檔名 stem 都算)對每個交付 → 目前 0 LEAK。
- harness-error:目前 0。
- 兩個 tb-fail 都不是粗心錯:MSHR_0001 的隱藏 TB 要求 `allocate_ready` 在特定週期為 1(組合 vs 暫存時序);
  Serial_Line_Converter_0001 同型。第二輪帶 assert 級 feedback 重派即見回饋是否夠用。
- **規格大小不預測傳輸死**:MSHR_0008 的 spec 17.5 KB(350 行)PASS,encoder_0022 的 1.5 KB 卻死;L0066 的
  「6.2–7.5 KB」相關是弱相關。三個重複死亡題(16qam_0006 / decoder_0011 / encoder_0009)是在 12:56 同時死的 →
  比較像 provider 侧事件;19:17 重啟後 10 派 10 過,三題下一波各再給一次機會。
- **strict 洩漏稽核對交付是錯口徑**:契約 top 名(= 公開 starter 的 module 名 = hidden before/ 的檔名 stem)在 `--strict`
  下必被標 LEAK;交付稽核改用 `--strict-no-public`(內容詞照收、公開面可見的詞不算)。`--strict` 本身語義不動。
- **健康窗不是固定 2h40m**:w15 從 19:03 探針到 23:16 最後一次派工,63 派 63 交付零死亡(≈ 4h20m),配額在第 64–66 派時才耗盡(23:26 三個同時死)— 配額視窗由總用量決定,「健康窗長度」只能事後量,不能拿來排程;處置不變(停派、不燒重試、≥ 3h 後單題探針;12-25 09:18 探針 2 分 46 秒落檔)。主 session 自己 05:28 的續跑輪也空轉了 3h48m(模型呼叫無產出)— 探針失敗就再等,不要連燒。
- **四種非 agent 的失分來源要分開記**(都不計 harness-error,但解讀分數時要扣):(1) TB 過度指定 9 件(public-only 不可解);(2) iverilog 13.0 自身崩潰 — 規格自己的 `parameter logic DATA_WIDTH = 24` + 模組本體即 segfault(fifo_to_axis_0001;主 session 以 agent 的 scratch/a_partial.sv 重現 rc 139,只改 `parameter int` 即 rc 0;L0086),另拒絕「複製在前」的串接 `{N{1'b0}, x}`(gaussian_rounding_div_0003)與 enum 三元(ir_receiver_0005);(3) Verilator lint 在參數退化點才報錯(interrupt_controller_0019:NUM_INTERRUPTS = 1 → `$clog2` = 0 → `{0{1'b1}}`;agent 只 lint 過 N ≥ 4)= 本 run 第一個 compile-error;(4) cid007-synth 600s 超時(gaussian_rounding_div_0022:1 時脈延遲 → 10 個 18×18 乘法器鏈)。
- harness 的 compile kind 不帶依賴:有 public/src 依賴的題(gcd ×N、gf_multiplier)agent 必須把依賴逐位元組複製進 solution/ 才過 — w15 的 gcd 5/5、gf_multiplier 3/3 PASS 都是這樣做的(收案後 solution/ 內含依賴副本,strict-no-public 稽核照樣 clean)。
- **第五次配額停派在 4h54m 健康窗之後**:12-25 09:18–14:12 73 派 73 交付零死亡,配額在第 74–76 派耗盡(14:12–14:17 三個同時死)— 健康窗一路拉長(2h40m → 4h20m → 4h54m),仍只能事後量;停派 3h28m 後探針 7 分落 DONE → 續派 3。
- **自檢通道的假陽性(L0087)**:`ab.py selfcheck --kind sim` 的 `sim — OK` 只看 vvp rc;agent 自寫 TB 以 `$finish` 收尾時,印了 FAIL 仍算 OK(single_number_0001:OK 底下 12 行 FAIL,agent 自己看出才沒被誤導;該題仍 PASS)。w16 12:33 起任務書要求自寫 TB 有 FAIL 必以 `$fatal` 收尾 — a2 可量其效果。
- **timeout 的長相固定**:7 件全為設計側斷言不符後掛死(隱藏 TB 等交握 / 等訊號永遠等不到),非 harness;w16 新增 perf_counters_0001、sync_serial_communication_0001。
- **TB 過度指定在 w16 再 +2**(skid_buffer_0001 `i_data`、static_branch_predict_0001 `register_addr_i`)→ 11 / 74;後者 = 規格 Interface 段漏列埠,與 §8.6.4 同一題 — 這一類該從計分面剔除或給「名稱提示」層回饋(待裁決,不是 agent 能修的)。
- **runner 自身失誤要記**:12:33 槽位未確認即補派 → 一度 4 在飛(並發 429 門檻 4–6,這次沒觸發);agents 自報越界越來越誠實(工作目錄外 stray 檔 / 目錄 ×5、一次只列出 taskpack 檔名 — 內容未讀、leak 稽核 clean、分數保留附註)。
- **a1 全量收案 268 / 268(18:40)**:67.5% PASS、零 harness-error / LEAK / 越界;w17 11 派 11 交付零死亡。字母尾段(vending → word_*)FAIL 集中在暫存器語義 / 延遲讀法 / synth 面積門檻 — 不是「不會寫」,是規格未定義處讀錯或優化深度不夠;a2 量 feedback 能救回多少。
- **a2 翻轉率 44%(45 收 20 過)**:feedback 救回的幾乎都是「一個未定義行為讀錯」— 極性、同步 vs 非同步、差一個週期的相位、封裝順序、規格表與本文二選一;救不回的多是「回饋只給刺激不給期望值語義」(apb_dsp_op_0002 同一測 14 / 15 兩輪)或推理鏈太長(TLB / AXI 交握 cadence)。
- **「TB 過度指定 = 不可解」要改口**:9 件 name-probing 裡 4 件名稱存在於 public/src(agent 改名 / 拿掉,cdc_pulse_0013 復原即過)、5 件是 TB 私有名(conv_encoder 的 `shift_reg` 從名稱推出語義也過);a1 無回饋時才不可解 → 任務書規則「保留起始碼內部名」(20:55)讓 a1 就能過。
- **timeout 要分三種**:(a) 設計側交握凍結(axi_alu_0001 / axil_precision_counter:AXI-Lite ready 在交握邊緣落下,手寫 cocotb master 邊緣後才輪詢 → 永遠等不到;a2 改握手層後變近失);(b) 綜合超時(gaussian_rounding_div_0022:10 個 18×18 鏈 → 範圍證明窄化為 11×10 / 11×18 並模組化,600s → 4s);(c) 負載相關(cascaded_adder_0001:a1 隱藏跑 4.4s / 59.5s / 未完,同段 vvp 0.02s;a2 未改語義即過)。a1 的 7 件 timeout 已翻 2、轉近失 2。
- **synth 面積門檻是 a2 救不了的**:vga_controller_0026(自備 TB 126 萬週期等價、面積 −28.6% vs 49%)、64b66b_encoder_0022(功能 13 / 13、面積 −8.9% vs −20%)— 自檢只給細胞 / 線數總量,不給「哪裡耗面積」→ 開放工具迴圈(yosys 逐模組面積)是下一個變因。
- **runner / 任務書在 a2 中途的兩條新規則**(候選 lesson L0088 / L0089):19:47 禁對 tools/agentbench/ 整個目錄 ls / find / grep(MSHR_0001、apg_0015 兩個 agent 的 `--include *.py` glob 掃到其他題的 private/tb/harness_library.py,自報、未用);20:55 保留起始碼內部名。第六次配額停派 22:30(a2 窗 18:38–22:30 ≈ 3h52m,殺 2 — 第三個剛好收完);agents 自報越界 4 件(另 axsd0001、lpf0004 打錯目錄建立後即刪)— 全部稽核 clean、DEVIATION 註記。

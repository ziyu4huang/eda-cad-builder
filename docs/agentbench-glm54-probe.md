# GLM-5.4 探針:第一個 agent 能力分數(SL5 前置)

> 2026-12-16;runner 端在外部(不入 repo,腳本存 `_builds/probe/`)。
> 目的(帳本 §7 序 6):對現有測量面跑第一次真 agent,拿**能力分數 + 失敗
> class 分布 + headroom 判定**,據此重排 [agent-ic-baseline.md](agent-ic-baseline.md)
> §4a 的轉錄優先序。**非官方 Pass@1 協定**(單發 + runner 端容許重派)→
> 分數屬「方向性對照」,不可直接對照 CVDP 官方排行榜(`comparable: no`)。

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

> **更正(2026-12-16)**:初版記 36/63(58.3%)。收案後全量重驗發現 gcd_0045 在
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

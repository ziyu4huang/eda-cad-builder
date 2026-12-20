# 交接文件 — 2026-12-20 00:40(toolloop-4 入帳 + 反思→固化迴圈落地後)

> 給下一位接手的人 / agent(任何 harness 皆可)。先讀這份,再讀 [AGENTS.md](../AGENTS.md)、
> [docs/todo.md](todo.md) §F 與 [docs/agentbench-glm54-probe.md](agentbench-glm54-probe.md) §10–§12。
> 文件與程式碼衝突時以程式碼與 `git log` 為準。本檔每次交接整份覆寫(不累積歷史版);
> 上一版在 commit `6aae3483a`。

## 1. 一句話現況

toolloop-4(SL5-b ③ agent 面:同 14 題、只換「回饋帶失敗情境」)**已全量入帳 = 4 / 14**
(tl2 同為 4 / 14,組成不同:新翻轉 microcode、perf_counters,退步 String_to_ASCII、
analog-mux;63 題面 53 / 63 淨 0)。反思→固化迴圈首次完整運轉:14/14 題根因分類,
固化物 = DSH plugin `@local/eda-agent-tools`(已安裝)+ pitfalls ×3。**沒有任何 agent 在跑**;
tmux 殘留見 §6。verify(本輪 docs-only 改動後)跑見 §2。

## 2. repo 層狀態

| 項目 | 狀態 |
|---|---|
| 本日 commit | `3e51a5063`(pitfalls ×2)、`b3ab51b56`(headless ZCode 派工 pitfalls + tl4 設定 bundle 源)、`a7f8ba2fe`(eda-agent-tools plugin)、`a1f8...` 前的 `6aae3483a`(兩平台 baseline + 交接)|
| verify(darwin)| docs-only 改動後重跑 **102 / 0 / 0**(`_builds/verify-tl4-docs.log`,EXIT=0);前一綠 = `verify 102 / 0 / 0`(`_builds/verify-tl3.log`)|
| baseline | 兩平台 **VERDICT: GREEN** @ `5d9d4c218`(`_builds/baseline-{local,linux}-tl3.log`);本輪只動 docs + 新增 `dsh-plugins/`(不進建置面),baseline 新鮮度不受影響 |
| 新目錄 | `dsh-plugins/`:`eda-agent-tools`(DSH Host plugin,已安裝進 desktop profile)、`tl4-llm-config`(toolloop-4 設定 bundle,**安裝已移除、源保留**)|
| 未 commit | ` M results.xml`(cocotb 暫存,**不 commit**)|
| 已知遺失 | toolloop-1 逐題 `a1/`(12-19 誤刪,分數有 tsv / results 為據)|

## 3. 這一輪做了什麼(細節 = 探針報告 §12)

### 3.1 toolloop-4 全量入帳:4 / 14

- 唯一變因 = §11.5 的「回饋帶失敗情境」(VCD 頂層訊號軌);任務書 / sc 上限 / 預算 45/90 / 併發 2 同 tl2。
- **新翻轉 ×2**(microcode、perf_counters):兩題回報逐字使用 trace 刺激面(@160ns、@560ns)
  → §10.4「隱藏 TB 看不到」的瓶頸對「可重現失敗點」有效。
- **退步 ×2**:String_to_ASCII(對 trace 的取樣語義推論錯)、analog-mux(結構閘,見 3.3)。
- **0 硬停、全題 ≤45 分**(中位 21 分、總 313 分),單題成本低於 tl2 — 成本紀律 ✓。
- **Harness 偏差(如實記,`comparable: no`)**:runner = DSH subagent(zai/glm-5.4,reasoning high),
  非 tl1–tl3 的 ZCode desktop 派工 — headless ZCode CLI 拿不到 keychain-bound OAuth。

### 3.2 反思→固化迴圈(首次制度化運轉)

- 反思報告 `_builds/probe/reflect-tl4.md`:14/14 題根因分類(回饋不足 2 / agent 能力 5 /
  runner 端缺陷 3 / 面 4)+ 固化清單。
- 固化物已落地:① `dsh-plugins/eda-agent-tools/`(agent 工具 `eda_runs_status` /
  `eda_run_log` + system-prompt guidance;profile 內 `applied` + 實測);② pitfalls
  「headless ZCode CLI 派不了 GLM-5.4」;③ pitfalls「sc 包裝缺結構閘」+「額度用滿後未驗交付」。
- **變因邊界(下一個變因候選)**:失敗情境 ≠ 判定時機 — trace 給刺激面,不給隱藏 TB 的
  取樣語義;固化方向 = feedback 失敗情境段加「斷言行號 / 觸發邊緣」一行(不改判定面)。

### 3.3 toolloop-4 浮出的 runner 端缺陷(待修,進 todo)

1. **額度用滿即失控**:encoder / ahuja 自檢 20/20 用滿後直接落 `DONE` 交付未驗證末版
   (encoder 面積曾過 28.95% 但末版功能破)。修法 = sc 範本額度剩 ≤2 時只准 compile,
   或 runner 端在 `DONE` 建立時自動驗證。
2. **`sc` 包裝的 spice 檢查缺官方結構閘**:analog-mux 自掃 960 AC 全過,w=15/30/40µm
   超 7µm/finger 一進 harness 即 INVALID_NETLIST。修法 = `sc spice` 先跑結構檢查。

## 4. 63 題面記分

tl2 之後 = **53 / 63**(CVDP 51/60 + AB3 1/1 + AB4 1/2);toolloop-4 淨 0 → 不變。
`comparable: no`(tl4 harness 偏差如 §3.1)。

## 5. 環境重現要點

- 一律 bash;工具在 `$STAGE_ROOT/bin`(`bash -c 'set +e; source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH"; …'`)。
- 容器內跑 `ab.py` 要帶 `LD_LIBRARY_PATH=/work/output/stage/lib`;Linux 全測帶 `BUILD_NPROC=9`。
- 長跑掛 tmux;查進度用 DSH plugin 工具 `eda_runs_status`(tmux + `_builds/*.log` + EXIT 標記
  一鍵快照)或 `tail _builds/<what>.log`;log 尾 `EXIT=` = 完成標記。
- 本 session 結束時 tmux 殘留:**無**(tl4-verify 已自然結束,EXIT=0)。
- toolloop 派工(下次實驗):DSH subagent + `dsh-plugins/tl4-llm-config` 安裝
  (`subagent-model-selection-settings` enabled,route = zai/glm-5.4;`reasoningEfforts high`);
  **實驗後移除 bundle 還原政策**。ZCode headless CLI 派不了 GLM-5.4(pitfalls)。
- 單題看回饋:`ab.py verify <pack> <solution> --results <dir>` → `ab.py feedback <pack> <run dir>
  --level assert`(失敗情境段;`--no-trace` 關 VCD)。

## 6. 待辦(建議順序)與待決策

| # | 項目 | 說明 | 狀態 |
|---|---|---|---|
| 1 | runner 端修法落地(sc 範本) | 額度剩 ≤2 保證末次 compile + `sc spice` 帶結構閘;改完 selftest 加斷言、兩平台全量 verify | **下一個建議動作** |
| 2 | feedback 失敗情境段加「判定時機」語義 | 斷言行號 / 觸發邊緣一行;不改判定面;對 String_to_ASCII 型退步直接有效 | 未開始 |
| 3 | toolloop-5(同 14 題、只加 #1+#2) | 併發 2;判讀與 tl4 對照 | 待 #1/#2 |
| 4 | §G ADB agent 面 50 題 / RTLLM 40 題 | todo §G;成本高,先壓單題成本 | 未開始 |
| 5 | SL5-b ④ 殘項 | 單回應輸出上限 / 工具呼叫硬上限由 runner 端強制 | 未開始 |
| 6 | `_builds/` 減肥(14G+) | 只刪明確 build 目錄,**絕不動 `output/stage`**;tl1/tl2/tl3/tl4 的 probe 證據 = 不可覆寫 | 待你決定 |
| 7 | toolloop-3 剩 8 題 | 建議不續跑;工作目錄可清(保留 ledger / wave map) | 待你決定 |

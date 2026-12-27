# 自我改進迴圈計畫 v3(SDL6–SDL10 — 基礎設施也是儀器)

> 2026-12-26 初稿。v2([self-improve-plan-v2.md](self-improve-plan-v2.md))SDL0–SDL4 已落地、SDL5 進行中
> (a1 268 / 268 收案:PASS 201 / FAIL 112;a2 回饋輪 20 翻轉 / 25 仍 FAIL / 42 待派)。v3 的燃料是
> 2026-12-26 這個 session:把 subagent 跑在本地 qwen4 上,**一天內 5 次「ran out of room」死亡、0 件 a2 翻轉**,
> 而整條 LLM 堆疊(DSH 設定 ↔ LM Studio ↔ 模型)沒有任何一道閘、知識只活在對話裡。v3 要補的是:
> **LLM 堆疊成為被驗證的儀器、知識成為住在 DSH 裡的可執行物、死亡自動分診、難題自動升級。**
> 同日已落地第一版:`@local/llm-doctor`(SDL6)與 `@local/dsh-knowledge`(SDL7),見 §3 ✅。

## 0. 心智模型(一句話)

> **工具鏈是儀器,LLM 堆疊也是儀器:醫生守儀器、知識庫守 agent;先驗後派、死亡即進料、教訓落成閘。**

v2 把失效收進帳本並落成閘,對象是 EDA 工具鏈;v3 把同一條血統往 **agent 基礎設施**延伸:
派工前先跑醫生(fail 不派)、死亡自動分診並寫帳、每個教訓同時落兩處 — repo 的閘(守工具鏈)與
DSH 知識庫的紀錄 + 偵測樣式(守每一個 session 的 agent)。

## 1. 2026-12-26 量到的缺口(v3 的燃料;全部可機判覆核)

| # | 量到的缺口 | 證據 | 迴圈缺口 → §3 |
|---|---|---|---|
| I1 | **subagent 死亡沒有閘、也沒有分診** | qwen4 一天 **5 次** `turn/end max-tokens`(high 64,768 tok / low 24,576 / off 102 KB 逐字重複);每次 2–3 分鐘後才由完成通知發現;帳本死亡列手寫 → 10 欄 ×3(L0088、L0090)| SDL6 醫生 `dsh.subagent.deaths`;SDL8 分診 |
| I2 | **可調的旋鈕只有兩個,卻沒人知道** | DSH `GenerateOptions` 無 penalty 欄位(dsh-llm README L183);LM Studio 忽略 `thinking_token_budget`(實測 50 → 仍 4,000 reasoning tok);模型預設 `operation.fields` 空(L0091)| SDL6 閘 `lms.model_defaults.sampling` / `lms.probe.thinking_budget`;SDL7 紀錄 K0001 K0002 |
| I3 | **DSH 設定漂移多日無人察覺** | 殘留 `qwen4-35b-a3b-uncensored`(伺服器沒有、含 `medium`)、`contextWindow 500224 > 載入 500000`;醫生第一次線上跑即 FAIL → 修 → 15 pass / 3 warn / 0 fail(L0093)| SDL6 全部 DSH 閘;§4 動線第 1 步 |
| I4 | **知識只活在對話** | DSH plugin 解剖(module loader / `main` keyed slot / `sidebar.panellist` / Fetch route 只准 GET)、loader Entry `options.{id,name}`、`/v1/models` vs `/api/v1/models` 形狀 — 全部重學一次(L0092)| SDL7 知識庫(digest + 工具 + 自動提醒) |
| I5 | **模型分級靠直覺** | a2 在 glm-5.4 翻轉 20 / 45(44%);qwen4 a2 **0 / 2**(icache、intc 皆 FAIL,且全部死亡);「low level run 省 token」與「難題升級」沒有規則 | SDL8 分級表;SDL9 a3 升級輪 |
| I6 | **並發 2 從沒被量過** | LM Studio `parallel 1` vs `maxActiveSubagents 2` 排隊;重載 `--parallel 2` 後實測兩併發 0.78 / 0.81 s vs 單 0.77 s | SDL6 閘 `dsh.subagent.max_active` / `lms.probe.parallel` |
| I7 | **醫生自身的可信度** | 第一版醫生誤報 4 個 row missing(L0092)→ loader 形狀修正 + 以 loader 形狀的 stub 做 selftest;負控 = 真實設定缺陷被抓到(FAIL → 修 → pass)| 醫生也走「檢查器自己也要被檢查」(v2 規則 8)|

> 結論:v2 說「瓶頸是知識的形態」;v3 再推一步 — **agent 跑在哪個模型、用什麼參數、死過幾次,也必須是知識的形態**:量得到、擋得住、查得到。

## 2. v3 的三層迴圈(互相餵料)

| 迴圈 | 週期 | 一步 | 產物 |
|---|---|---|---|
| **A session 迴圈**(分鐘)| 每一波 | `llm_doctor` 準入 → 依分級派工 → 死亡分診(寫帳 + 收案)→ `dsh_knowledge add` | 帳本終端列、知識紀錄、醫生報告 |
| **B phase 迴圈**(小時)| 每個 phase 收尾 | `eda-retro.sh` → lessons.tsv → 分流(tool > skill > pitfall > debt)→ `knowledge-sync` → commit 自有 hunk | 列數只增、open = 0、知識庫同步 |
| **C iteration 迴圈**(天)| SDL6 → SDL10 | 一個變因 + 機判驗收 + 三層階梯(proven / smoke / regression 不變)| baseline-metrics §6 一列 |

## 3. 迭代計畫(SDL6–SDL10;每階段 = 一個變因 + 機判驗收)

| 階段 | 做什麼 | 驗收(全部成立)| 構面 |
|---|---|---|---|
| **SDL6 堆疊醫生** ✅ v0.1(2026-12-26;`dsh-plugins/llm-doctor`:21 閘、`llm_doctor` 工具、`/llm-doctor`、側邊欄頁、判定日誌;線上 15 / 3 / 0 / 1 / 2;負控 = 真實缺陷 FAIL → 修 → pass;`node lib/selftest.mjs` 走完閘 + Host 接線)| ① 閘:DSH 組態(路由 / maxTokens / reasoningEfforts ⊆ allowed_options / 預設 reasoning / allowlist / maxActiveSubagents vs parallel / 憑證)+ 死亡掃描 + LM Studio 線上探針;② 一個運算三個入口(頁 / 工具 / 指令);③ 報告落盤。**下一步**:準入接線 — `eda_sdl5_dispatch_log` / 派工前呼叫醫生,fail > 0 拒派;zai-coding-plan 路由可達性(quota 端點)閘;複盤時自動跑 deep | 醫生 0 fail 才准派工(§4 動線第 1 步);`dsh.subagent.deaths` 命中 → 當波不得重派同模型;每個 DSH 閘的 hint 都指向可改的檔或指令;**負控**:改壞一個設定 → 對應閘必紅(已實證 K0093)| ②③④ |
| **SDL7 知識庫** ✅ v0.1(2026-12-26;`dsh-plugins/dsh-knowledge`:JSONL store、`dsh_knowledge` 工具 search/get/add/check、系統提示摘要、`tools/post-execute` 自動提醒(實測 K0010 sed 提醒)、側邊欄頁、14 筆種子;selftest 31 項)**✅ 帳本 → 知識庫單向同步**(2026-12-26 晚;`tools/knowledge-sync.{sh,py}`:landed ∧ class H/K/P/T → `project=eda-cad-builder` 紀錄;實跑 **63 選取 = 61 同步 + 2 精選別名略過(L0088→K0011、L0089→K0010),store 17 → 78**;`--check` rc 0、重跑 61 不變;T 類偵測樣式 **7 / 8**(6 筆隨同步 + L0089 經 K0010);`at` = 帳本日期 → 摘要最新 8 筆仍為 K0017…K0010;證據指針 `docs/lessons.tsv#L####` 放 evidence(外掛 normalizeRecord 只保留固定欄,自創欄會被吃掉);selftest 24 項(含以外掛本尊 store.js 對拍:normalizeRecord 一筆不掉、detect 必中 / 必不中、摘要不變)**下一步**:醫生報告的 fail 閘 → 自動 `add`;retro 收尾自動呼叫同步;兩支 node selftest 進 proven(容器無 node 前先 SKIP)| ① 紀錄 = 症狀 / 根因 / 修法 / 證據 / 標籤 / 工作區 / 可選偵測樣式;② 摘要進系統提示(TEAM_POLICY+10,每工作區最新 N 筆);③ 偵測樣式命中 → 修法附加在該次 bash 結果後(不擋)。| 摘要出現在每個 agent 的系統提示(已實證);偵測樣式覆蓋率 ≥ 50% 的 T 類教訓(**已達 7 / 8**);**負控**:符合樣式的指令必附提醒(已實證 K0010、K0053 `local a="…" b="$a"`)、不符合的不得附(已實證)、重複標題不重複入庫(selftest);同步的負控:壞帳本列 → rc 2 不寫、`--check` 過期 → rc 1 不寫、非同步寫的行逐位元組保留 | ③④ |
| **SDL8 死亡分診與模型分級** ✅ v1(2026-12-27;`tools/agentbench/sdl5-triage.{sh,py}` + `eda_sdl5_triage` 工具 + `sdl5-dispatch-log.sh` 升級閘)| ① `eda_sdl5_triage`:掃近期子 session log(`session.v4.jsonl.zstd`),`turn/end` 分類 — max-tokens 再分 **reasoning-spiral / text-loop / output-cap / context-overflow**(第 4 型是校準時新發現:gguf 死亡 out=582、total=65536 = 上下文滿)、`error` 含 429 → quota-429(ratelimit / QUOTA)、其他 → transport-fail、無 turn/end → 在飛 / stalled(stall 註記);對映 `_builds/sdl5/<task>/<attempt>` 只認第一則 user/message 的工作目錄(label 是自由文字);只對帳本仍顯示在飛的嘗試寫列(已終端 = 不重複),一律走 `sdl5-ledger-row.sh`;max-tokens 死亡有落盤檔 → `ALLOW_UNFIN=1` 收案(D14);配額死亡不收案。② 分級:Σ_嘗試 max(帳本 max-tokens 列, 時窗內 session)— 手寫歷史列字樣不一,session 才可信;T2 ≥ 2 死亡 → glm-5.4、T1 a2 → qwen4 off、T0 → qwen4 off。③ 升級閘在 `sdl5-dispatch-log.sh`:同題 ≥ 2 列 max-tokens 死亡 → exit 3 不寫,`ESCALATED=1`(DSH `escalated: true`)才放行;配額 / 傳輸不算。**下一步**:死亡 → 帳本 < 5 分(由 `eda_sdl5_status` 的 SUSPECT 提示觸發;SDL10 掛 events 自動跑);每 100 派工死亡數於下一波量;醫生 gDeaths 改用同一掃描器(D15 = C)| 回放 **2026-12-26 的 10 次死亡全對**:7 max-tokens = reasoning-spiral ×5(ir receiver / intc 0019 / interrupt 0014 / icache ×2,含 64768 / 64768 的 202 KB reasoning)+ text-loop ×2(107 KB / 102 KB、214 / 65 步)、context-overflow ×1(gguf engine test,非 SDL5 題 → 未對映不寫)、quota-429 ×2(scrambler_0018、sdram_controller_0001 — 閒置 21h 的兩件 SUSPECT,當場寫 ratelimit / QUOTA 列);7 筆舊死亡全部 `already-terminal`、36 個 completed session 零產出、重跑 0 寫列;帳本列 9 欄 `--check` 綠;selftest **17 / 17**(合成 fixture 即時 zstd 壓縮,不入 binary)、升級閘 selftest **5 / 5**(2 死亡 → exit 3 不寫 / ESCALATED 放行 / 配額不擋 / 不在 tasks.txt)、L1 proven 32 → **34 checks / 0 unexpected**;**負控**:completed / 在飛 / 非 subagent / 未對映 / 壞檔 皆不寫;tier 真實對照:icache a2 = 3 死亡 → T2 ESCALATE、interrupt_controller_0014 = 2 → T2。**待量**:每 100 派工死亡數 71% → ≤ 10%(下一波) | ④⑤ |
| **SDL9 a3 升級輪** | a2(qwen4-off)仍 FAIL 的題 → a3(glm-5.4,feedback 附加):`agent-prep.sh` 支援 a3(PREV= 鏈)、`sdl5-status` / `wave-stats` 每輪獨立計數、每波配額預算;zai 配額停派協定沿 w13–w18 | a3 翻轉率 ≥ a2 的 44%(在 T2 集合上);每次翻轉的 token 成本依分級入帳(baseline-metrics §5);**負控**:a3 不得重跑已在 a2 PASS 的題(腳本拒絕)| ⑤ |
| **SDL10 復盤自動進料** | `tools/eda-retro.sh` 學會三個新來源:死亡掃描、醫生報告(`~/.dsh/llm-doctor/verdicts.jsonl`)、知識新增(`dsh_knowledge add`)→ 自動產草稿列;baseline-metrics §3.4 新指標:死亡 / 100 派工、提醒命中數、醫生 fail → 修的延遲、知識庫偵測覆蓋率;handoff §4 由產物餵養 | 任一 session 收尾 ≤ 10 分鐘產出 open = 0 的帳本;指標可由檔案重算(無人工填寫);**負控**:塞一筆假死亡 → 分診必報、retro 草稿必含 | ③④ |

### 3.1 為什麼是這個順序

- **SDL6 先於 SDL8**:死亡分診要靠醫生的閘定義「什麼是壞設定」,否則分診只能記帳不能預防。
- **SDL7 與 SDL6 並行**:醫生是儀器,知識庫是記憶;兩者都不改變 SDL5 的 runner,風險最低。
- **SDL8 先於 SDL9**:先確定「哪些題該升級」再開 a3,否則 a3 會把配額花在 qwen4 本來就能過的題上。
- **SDL10 最後**:它是把前四階段的產物自動收進帳本,前提是產物格式已穩定。

### 3.2 構面覆蓋矩陣

| 構面 | SDL6 | SDL7 | SDL8 | SDL9 | SDL10 |
|---|---|---|---|---|---|
| ① 建置更快 | — | — | — | — | — |
| ② 品質更穩 | **21 閘 + 探針** | 檢查器被檢查(selftest 31) | 死亡分類可回放 | — | 來源自動化 |
| ③ 錯誤更少 | 設定漂移當場抓 | **知識進系統提示 + 自動提醒** | 死亡列腳本化 | — | 帳本自動進料 |
| ④ 流程更順 | 先驗後派 | 一個運算三入口 | 死亡 → 路由建議 | 每輪計數 | ≤ 10 分復盤 |
| ⑤ Agent 解題 | 準入拒派 | agent 查得到坑 | 分級派工 | **a3 升級** | 成本入帳 |

## 4. 每一波的標準動線(v3 固定)

```
tools/eda-resume.sh                                   # 0 唯讀;exit 3 → 只追蹤
llm_doctor run                                        # 1 准入:fail > 0 → 先修設定,不派工
dsh_knowledge search <task class>                     # 2 (摘要已自動在系統提示;需要細節才搜)
eda_sdl5_dispatch_log → sdl_dispatch(依分級表選模型 / effort)   # 3 派工;lmstudio 一律 reasoning_effort off;同題 ≥ 2 次 max-tokens 死亡 → 閘拒絕(escalated: true 才放行)
完成通知 / status 的 SUSPECT → eda_sdl5_triage(apply: true)   # 4 死亡 = 分類 → sdl5-ledger-row.sh 列 + ALLOW_UNFIN=1 收案 + 路由建議
dsh_knowledge add(新坑)                                # 5 當場入知識庫,附證據
tools/eda-retro.sh --write → 分流 → lesson-lint       # 6 lessons.tsv open = 0
tools/knowledge-sync.sh [--check] → commit 自有 hunk   # 7 兩處知識同步(tsv → jsonl 單向);共用檔只 commit 自己的 hunk
```

驗收線(沿 v2 §5,加兩條):**舊坑復發 = 0**;**醫生 fail = 0 才派工;同題兩次死亡必升級**。

## 5. 與現有驗收的接線(不新增平行體系)

- 三層階梯不變:知識庫同步的 selftest 已進 `tools/baseline.sh proven` A 段(`knowledge-sync`,L1 31 → 32 checks,2026-12-26 實跑 29 ok / 0 unexpected);醫生與知識庫外掛的兩支 `node lib/selftest.mjs` 待接(容器無 node → 先 SKIP 帶理由)。
- `docs/lessons.tsv` 仍是 repo 面的唯一帳本;知識庫是 **DSH 面**的鏡像 + 偵測樣式(同步腳本單向 tsv → jsonl,避免雙寫)。
- baseline-metrics §6 每階段一列;§3.4 新指標全部可由 `~/.dsh/llm-doctor/verdicts.jsonl`、`~/.dsh/knowledge/pitfalls.jsonl`、`_builds/sdl5/ledger.tsv` 重算。
- 收案規矩沿 `eda-dispatch` §四;長跑沿 `eda-long-run-protocol`;派工沿 `eda-sdl-loop` 的 `sdl-worker` seal(醫生與知識工具對 worker 不可見,只有主 session 用)。

## 6. 非目標(本計畫外)

權重訓練;Xcelium 面;LLM 評審題;**未經人裁決的自動配額花費**(a3 走 zai 配額,每波仍由人決定是否開);改 DSH 核心(只做外掛);LM Studio 以外的本地伺服器(可加閘但不承諾)。

## 7. 前置與待裁決

| # | 事項 | 建議 |
|---|---|---|
| D9 | 剩餘 42 件 a2 的路由 | 全走 `zai-coding-plan/glm-5.4`(qwen4 a2 已證 0 / 2 且 5 死);qwen4 留給 T0 / T1 且 off + 24576 |
| D10 | LM Studio 抗重複 | My Models → qwen4 → Default Parameters 加 `presence_penalty 1.5`(DSH 送不出;醫生閘 `lms.model_defaults.sampling` 驗)|
| D11 | lmstudio 路由預設 reasoning | 改 `off`(此路由只服務 worker);聊天用別的路由 |
| D12 | 知識庫位置 | store 在 `$DSH_HOME/knowledge/`(跨專案),種子在 repo `dsh-plugins/knowledge/lib/seed.json`(可審、可重播);不同步進 git 的只有 runtime 新增 |
| D13 | 分級門檻 | T0 / T1 / T2 的定義先以「a1 class + feedback 型態」粗分,SDL8 回放 5 件死亡校準後再細化 |
| D14 | SDL8 分診是否自動收案 | 死亡即 `ALLOW_UNFIN=1` 收案(帳本 done=no)— 本 session 實證可行,建議照做 |
| D15 | 分診掃描器的家(2026-12-27 裁決 C)| 掃描 / 分類 / 寫列 / 收案都在 repo:`tools/agentbench/sdl5-triage.py`(python + `zstd -dc`),兩個外掛都只呼叫腳本;醫生 gDeaths 下一輪切到同一掃描器 |
| D16 | 升級規則的形態(2026-12-27 裁決)| 閘,不是提醒:`sdl5-dispatch-log.sh` 同題 ≥ 2 列 max-tokens 死亡 → exit 3 不寫;`ESCALATED=1`(DSH `escalated: true`)聲明換了更強的模型才放行 |
| D17 | 兩件 SUSPECT(2026-12-27 已處理)| `scrambler_0018/a2`、`sdram_controller_0001/a2` = glm-5.4 配額 429 死亡(非 max-tokens)→ triage 寫 ratelimit / QUOTA 列,槽位釋放;重備重派走 SDL9 |

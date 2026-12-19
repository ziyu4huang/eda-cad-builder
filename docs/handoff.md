# 交接文件 — 2026-12-19 19:35(toolloop-3 作廢 + SL5-b ③ harness 落地後)

> 給下一位接手的人 / agent(任何 harness 皆可)。先讀這份,再讀 [AGENTS.md](../AGENTS.md)、
> [docs/todo.md](todo.md) §F 與 [docs/agentbench-glm54-probe.md](agentbench-glm54-probe.md) §10–§11。
> 文件與程式碼衝突時以程式碼與 `git log` 為準。本檔每次交接整份覆寫(不累積歷史版);
> 上一版(toolloop-3 中止後的跨 harness 交接)在 commit `3c9986d14` 之前的工作樹,未單獨 commit。

## 1. 一句話現況

repo 本體已 push 到 `origin/main` = 本檔所屬 commit(主題 `docs: linux baseline refresh for 5d9d4c218 …`;sha 以 `git log -1` 為準 — 本檔寫不進自己的 sha)。toolloop-3(任務書生成側紀律)**作廢入帳**
(0 / 6,變因無效);**SL5-b ③ 的 harness 側落地**:`ab.py feedback` assert 級對 cocotb 面帶
「失敗情境」(失敗點前的頂層訊號變化 = agent 可在自己 TB 重現的刺激)。darwin
`verify.sh` **102 / 0 / 0**;Linux 與 baseline 結果見 §2。**沒有任何 agent 在跑**;
tmux 殘留見 §6。

## 2. repo 層狀態

| 項目 | 狀態 |
|---|---|
| `origin/main` | 本檔所屬 commit(見 §1)。本日 commit:`3c9986d14`(harness 失敗情境 + toolloop-3 入帳)、本檔所屬 commit(兩平台 baseline doc + 本檔);更早 `168e1e058`(toolloop-2 報告 §10)、`20e0a65cf`(selfcheck 非 HDL 題預設 spice)|
| verify(darwin)| harness 修改後 **102 / 0 / 0**(`_builds/verify-tl3.log`;cocotb2 gate 多了 sweep 路徑 ×10 + 失敗情境 ×3;selftest 第 18 斷言)|
| verify(linux)| harness 修改後斷網全測 **verify 102 / 0 / 0、regression 66 / 0 / 0**(`_builds/baseline-linux-tl3.log`,git `5d9d4c218`;中斷/重跑皆 GREEN) |
| baseline | darwin `tools/baseline.sh local` → **VERDICT: GREEN**(audit PASS、verify 102 / 0 / 0、regression 64 PASS / 0 FAIL / 2 SKIP,與 commit 版無 suite 變化;`_builds/baseline-local-tl3.log`);linux `tools/baseline.sh linux`(BUILD_NPROC=9)→ **VERDICT: GREEN**(build → verify → regression → audit 全過;`_builds/baseline-linux-tl3.log`)。兩平台 doc 都重生並隨本檔 commit |
| 未 commit | ` M results.xml`(cocotb 暫存,**不 commit**)|
| 磁碟 | 被追蹤樹 ~1.7 GiB / 155k 檔(`vendor/src/` 佔 99%);`_builds/` ~14G + docker volume(全是 gitignored 產物)|
| 已知遺失 | toolloop-1 的逐題 `a1/` 證據(`_builds/probe/tl/<task>/`)於 12-19 被誤刪(分數仍有 tsv / `results_tlfinal/` 為據,報告 §9.5 已標)|

## 3. 這一輪做了什麼(細節 = 探針報告 §11)

### 3.1 toolloop-3 處置 = (a) 中止入帳、不續跑

- 6 題收案 **0 / 6**(45 分口徑 0 / 5、75 分口徑 0 / 2);token 8.62M;單回應 ≥ 5 萬 token 9 次、
  `length` 4 次;String_to_ASCII 從 PASS 退步。判讀:任務書「≤ 150 行」對生成階段無強制力、
  預算放寬無翻轉(樣本 6 題,不是定論;這 6 題不含 toolloop-2 翻轉的 3 題)。
- 剩 8 題未派(`_builds/probe/tl3/<task>/a1/` 是空殼):microcode_sequencer、perf_counters、
  simple_spi、static_branch_predict、vga_controller、wb2ahb、ahuja、analog mux。**不建議續跑**;
  工作目錄留著,要重用先清 `a1/`。
- 用量腳本換好 id 的版本 = `_builds/probe/tl3u_model_usage.py` / `tl3u_timing.py`
  (輸出 `tl3_dispatch_usage.{tsv,out}`、`tl3_timing.out`);原 `tl3_*.py` 的 id 清單仍是 tl2 的。
- 63 題面分數不變 = toolloop-2 的 **53 / 63**。

### 3.2 SL5-b ③ harness 側:`ab.py feedback` 失敗情境(`3c9986d14`)

- **機制**:`cocotb2.sh` 收到 `AB_TRACE_DIR` 時多編一棵 dump 樹(`-s ab_dump`;
  `$dumpvars(1, <top>)` = 交付設計的埠 + 頂層內部訊號),路徑走 `+ab_trace` plusarg
  (sweep 逐跑各自落檔),log 前後 `AB-TRACE-BEGIN/END`;> 1 MiB 的 VCD 存 `.vcd.gz`。
  `ab.py` 在 `_run_verifiers` 對 cocotb 政策的 verifier 開追蹤(落 run dir 的
  `trace-cocotb2/`),`build_feedback` 在 assert 級 + verifier FAIL 時對每個失敗測例
  (最多 3 個)列「失敗時刻前最後 24 個變化點」+ 窗口起點基準值。
- **邊界**:輸入 = TB 的刺激、輸出 = agent 這一版的輸出、訊號名 = 它自己的識別字;
  不含 TB 原始碼 / 私有名 / 期望值。outcome 級、PASS 的 verifier 不回;
  `verify/run/sweep --no-trace` 不落檔。
- **成本**:CVDP 實測 VCD 1–32 KB(1 Hz 時脈的 stopwatch sweep 可到 12 MB → gzip 後 1–3 MB)、
  wall 差 < 0.1 s(gzip 另加數秒)。
- **已做的預覽**:對 toolloop-2 的 9 個 FAIL 終態快照重跑 verify + feedback → 
  `_builds/probe/fb_tl4_preview/<task>.md`(每題 7–75 行情境;可先看 agent 將會拿到什麼)。
- **未做**:agent 面實跑(toolloop-4);tb-print 面(RTLLM / VeriScope 的 sim-iverilog)未接。

## 4. 接手前一定要知道的事

1. **子代理同時連線上限 = 2**(provider 限流 `[1302]`);被限流的實驗作廢、不計。
2. **絕不重跑 `_builds/probe/tl_prep.sh`(或任何 prep)來測小改**:它第一步 `rm -rf` 工作目錄。
   每輪用獨立目錄與獨立 prep。
3. **新建 / 改過的 agent 定義要驗 profile 生效**(派 1 題後看 usage DB 的 `variant` 欄)。
4. **verifier / 判定層 / 工具鏈 binary 一改,先前的自檢結果作廢**:本輪動了 `cocotb2.sh`
   (verifier)與 `ab.py`(回饋層)→ 判定邏輯零動,但 toolloop-4 要重新驗 profile 與收案流程;
   `tl2` 的 53 / 63 分數不受影響(已對 9 題 FAIL 快照重驗,判定面一致)。
5. **`cocotb2.sh` 的 sweep 路徑是雷區**:demo 自含題只走單跑;selftest / verify gate 現在都蓋
   sweep 路徑(12-19 實證:把函式插錯位置讓 sweep 題全判 FAIL,demo 單跑看不出來)。
6. **ngspice binary 帶 GPL 面**(vendored FFTW,靜態連結):內部使用沒問題,對外散佈要意識到。
7. **ADB 內容授權 = CC-BY-NC-4.0**:這個 family 不進商用部署面。
8. **產物不得含本機絕對路徑**:push 前 `git grep -n '/Users/' origin/main..HEAD`。
9. **平台限定題**:macOS 上 3 題 ADB SKIP 不計分,分數檔要寫明平台與計分題數。
10. **寫記錄檔不要在未加引號的 heredoc 裡寫反引號**;bash 字串裡變數後緊接中文 / 全形標點
    寫 `${var}`(否則「unbound variable」亂碼)。
11. **`source builder/common.sh` 會 `set -euo pipefail`**:診斷腳本 source 後補 `set +e +o pipefail`。

## 5. 待辦(建議順序)與待決策

| # | 項目 | 說明 | 狀態 |
|---|---|---|---|
| 1 | **toolloop-4**(SL5-b ③ agent 面)| 同 14 題、同 toolloop-2 協定(`variant high`、45 / 90 分、`sc` 20),只換回饋帶失敗情境;**並發 2**;成本同 tl2 量級(數千萬 token、5–6 小時)| 待你決定何時跑 |
| 2 | SL5-b ④ 殘項 | 單回應輸出上限 / 工具呼叫硬上限由 runner 端強制(任務書無效已實證)| 未開始 |
| 3 | tb-print 面接失敗情境 | sim-iverilog 的 TB 多半逐向量印期望值,需求較低;要接再評估 | 未開始 |
| 4 | ADB agent 面實跑 50 題、RTLLM 40 題 | todo §G;成本高,先壓單題成本 | 未開始 |
| 5 | `_builds/` 減肥(14G)| 只刪明確的 build 目錄,**絕不動 `output/stage`** | 待你決定 |
| 6 | toolloop-3 剩 8 題 | 建議不續跑;工作目錄可整個刪(保留 `ledger_tl3.tsv` / `tl3_wave_map.txt`)| 待你決定 |

## 6. 環境重現要點

- 一律 bash;工具在 `$STAGE_ROOT/bin`(`bash -c 'set +e; source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH"; …'`)。
- 容器內跑 `ab.py` 要帶 `LD_LIBRARY_PATH=/work/output/stage/lib`;Linux 全測帶 `BUILD_NPROC=9`。
- 長跑掛 tmux;本 session 結束時 tmux 殘留:**無**(兩個 session 都已自然結束)。
- 單題看回饋:`ab.py verify <pack> <solution> --results <dir>` → `ab.py feedback <pack> <run dir>`;
  run dir 內 `trace-cocotb2/*.vcd[.gz]` = 追蹤。

# 交接文件 — 2026-12-17(benchmark 擴充輪)

> 給下一位接手的人 / agent。先讀這份,再讀 [AGENTS.md](../AGENTS.md) 與
> [docs/todo.md](todo.md) §G。這裡的每個數字都標了權威出處;文件與程式碼衝突時以程式碼與
> `git log` 為準。本檔每次交接整份覆寫(不累積歷史版)。

## 1. 一句話現況

agent benchmark 從 275 pack 擴到 **860 pack**(ADB 2→46、RTLLM 0→40;CVDP 268、VeriScope 501
不變),verify 從 96 項增到 **100 項**,兩平台全綠並已推送 origin。主體 commit = `44f8efa14`,
其後一個小 commit 修 RTLLM NOTICE 的絕對路徑(見 §4 第 5 點)。

## 2. 本輪交付

| 項目 | 結果 | 關鍵檔案 |
|---|---|---|
| ADB(Analog Design Bench) | **46/50** pack;4 題 fail-closed 拒收並留痕 | `tools/make_adb_taskpack.sh`、`tools/agentbench/adb_transcribe.py`、`tools/agentbench/taskpack/adb/`、快取 `vendor/src/adb-fixture/` |
| RTLLM | **40/50** pack;10 題拒收(8 題官方參考解在 iverilog 不過自家 TB、2 題模組名與描述不符) | `tools/make_rtllm_taskpack.sh`、`taskpack/rtllm/`、快取 `vendor/src/rtllm-fixture/` |
| ADB verifier | 執行官方 gate(官方 `check_circuit.py` 原文)+ 讀官方 `reward.json`;solved ⇔ 全 checks 過 | `tools/agentbench/verifiers/ngspice-sky130.sh`、`verifiers/adb/`(shim、`adb_deckfix.py`、`judge.py`) |
| Harness | metric 層、逐 verifier 回饋政策、verify 路徑不存在回 rc 2、`sim-iverilog` 的 `srcs` 前導源 | `tools/agentbench/ab.py`、`verifiers/sim-iverilog.sh`、`tools/agentbench/README.md` |
| Skill | 收題標準動線 + 踩坑表 + 正控失敗鑑別階梯 | `.agents/skills/eda-bench-collect/SKILL.md`(AGENTS.md 動線 F) |
| 文件 | 查證表、判定表、待辦、帳本、坑索引 | `docs/agent-benchmarks.md`、`docs/agent-ic-baseline.md`、`docs/todo.md`、`docs/baseline-metrics.md`、`docs/pitfalls.md`(+18 列) |

## 3. 驗證證據(皆對最終程式碼;log 在 `_builds/`,gitignored 但恆存)

| 檢查 | darwin arm64 | linux arm64(斷網容器) | log |
|---|---|---|---|
| `tools/verify.sh` | 100 / 0 / 0 | 100 / 0 / 0 | `verify-final.log`、`linux-verify.log` |
| `tools/audit-offline.sh` | PASS | PASS | `audit-final.log`、`linux-verify.log` |
| ADB 雙向自檢(官方解必 PASS、starter 必 FAIL) | 46/46 + 46/46 | 46/46 + 46/46 | `adb-final-a.log`、`adb-final-b.log`、`adb-linux-all.log` |
| ADB 拒收表新鮮度(表內題正控仍 FAIL) | 4/4 | — | `adb-gen-fresh.log` |
| RTLLM 自檢 | 40/40 + 40/40 | 抽樣閘(verify 內) | `rtllm-selftest-final.log` |
| `agentbench.sh selftest` | 十五斷言 PASS | — | `agentbench-selftest-final.log` |
| `ab.py check`(私有識別字不得進 skill) | 860 pack / 703 識別字零外洩 | — | — |
| 產生器 `--check`(byte-identical) | ADB、RTLLM 皆 0 mismatch | — | `adb-check.log`、`rtllm-check.log` |

**本輪沒有跑 `tools/regression.sh`**:沒動任何工具鏈組件(只有 harness、taskpack、文件)。
之後一旦動到 builder(例如 §5 的 FFTW),必須兩平台重跑 regression 對照 baseline。

## 4. 接手前一定要知道的五件事

1. **ADB 官方數字定義在 Linux/glibc。** macOS 的 libc 亂數流(`.option seed=` 的 MC 樣本)與
   libm 收斂路徑不同,官方參考解在 macOS 會在邊際檢查不過、在 Linux 斷網容器通過。拿 macOS
   的分數和官方 leaderboard 比對邊際 MC 題是沒有意義的。照 provenance 建 ngspice-46 重跑,
   數值與 47 完全相同 — 版本不是因。
2. **官方 ngspice binary 連 `libfftw3`**,本 suite 的 ngspice 沒有。`fft` 頻譜檢查因此不可比,
   gilbert-cell-mixer 那題兩平台都失敗。
3. **ADB 內容授權 = CC-BY-NC-4.0**(商業使用需書面許可;代碼 Apache-2.0)。每個 pack 的
   `NOTICE.md` 都載明。這個 family 不進商用部署面。
4. **verifier 或判定層一改,先前的自檢結果作廢。** 本輪實證:判定層 regex 放寬後,一枚
   「面積檢查 OK 行」被誤判為結構違規,兩平台都會錯判一題;darwin 抽樣閘全綠,是 Linux 全量
   自檢抓到的。判定層已抽成 `verifiers/adb/judge.py`(`--selfcheck` = verify gate)。
5. **產物不得含本機絕對路徑。** push 前掃描才發現 40 個 RTLLM `NOTICE.md` 含
   `/Users/<帳號>/…`;已改成 repo 相對路徑。push 前務必跑
   `git grep -n '/Users/' origin/main..HEAD`。(`vendor/src/*` 的上游產物與被追蹤的
   `results.xml` 仍有舊的絕對路徑,屬 origin/main 既有狀態,本輪未處理。)

## 5. 待辦(建議順序)與待決策

| # | 項目 | 說明 | 狀態 |
|---|---|---|---|
| 1 | **vendor fftw + ngspice `--enable-fftw`** | 對齊官方組態、救回 mixer 題(從 `DYNAMIC_REJECT` 除名即可)。屬工具鏈變更:兩平台重建 + regression 對照 baseline | **待你決定** |
| 2 | **平台閘**(`task.yaml` 的 `platforms:`,`ab.py` verify/run/sweep 遇不支援平台跳過不計分) | 現在 3 題平台敏感題為了兩平台一致而整題不產出;有平台閘就能在 Linux 計分 | **待你決定** |
| 3 | ADB agent 面實跑 | 46 題;官方時限 2h/題,runner 預算另訂 | 未開始 |
| 4 | ④ PlaceReasoner-Bench 16 題 | 真收錄目標;需 Nangate45 platform external repo + macro-placement verifier,多日工程 | 只完成前置盤點(`docs/todo.md` §G) |
| 5 | ⑤ AnalogLayoutWorld / ICLayout-Bench | 快取已在 `vendor/src/*-fixture/`;需新建 layout verifier | 只完成前置盤點 |
| 6 | agent 端 selfcheck 加 `struct` kind | pack 的 `public/opt-analog-arena/` 已有官方 checker,可讓 agent 自跑結構閘 | 未開始 |

## 6. 環境狀態與如何重現

- **工作樹**:`git status` 應只剩 ` M results.xml`(cocotb 每次跑會重生,**不 commit**)。
- **背景**:無殘留 tmux session、無殘留 docker 容器。
- **Linux 驗證樹**(named volume `eda-linux-u22gcc13`):harness 已同步到本輪狀態
  (`tools/agentbench/`、`tools/verify.sh`、`tools/build.sh`、`.agents/skills/eda-bench-collect/`)。
  臨時在容器內跑 `ab.py` 要帶 `LD_LIBRARY_PATH=/work/output/stage/lib`,否則 stage python
  載不起來、看起來像全部 0 秒 FAIL。
- **重現 ADB 雙向自檢**(darwin 約 25 分鐘,掛 tmux):

  ```bash
  tmux new-session -d -s eda-adb-self "cd \$(git rev-parse --show-toplevel) && \
    { bash tools/make_adb_taskpack.sh --selftest >> _builds/adb-selftest.log 2>&1; \
      echo \"EXIT=\$?\" >> _builds/adb-selftest.log; }"
  ```

- **改了轉錄器 / verifier / 判定層之後**:`--check`(換一個 cwd 再跑一次)→ `--selftest` →
  兩平台全量自檢 → 兩平台 `tools/verify.sh`。細節照 AGENTS.md 動線 F 與 skill。
- **長跑一律掛 tmux**(log + `EXIT=` 行),不要用 agent session 的背景 job。

## 7. 檔案導覽(本輪新增)

| 路徑 | 用途 |
|---|---|
| `tools/agentbench/adb_transcribe.py` | ADB 轉錄核心:AST 角色分析、`DYNAMIC_REJECT` 表、36 條 S0 斷言、`--check` / `--list-rejected` / `--emit-rejected` |
| `tools/agentbench/verifiers/adb/judge.py` | ADB 判定層;`--selfcheck` 10 條斷言 |
| `tools/agentbench/verifiers/adb/ngspice` + `adb_deckfix.py` | 容器路徑解析層(deck 交給真 ngspice 前改寫) |
| `tools/agentbench/verifiers/adb/check_circuit.py` | 官方結構閘原文(取自 base image,Apache-2.0) |
| `tools/make_adb_taskpack.sh`、`tools/make_rtllm_taskpack.sh` | 產生器驅動(`--check` / `--selftest` / `--only`) |
| `.agents/skills/eda-bench-collect/SKILL.md` | 收題動線、三層自檢、踩坑表、回饋邊界、正控失敗鑑別階梯 |

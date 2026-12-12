---
name: eda-baseline
description: 統一 baseline workflow — 驗收三件套(audit/verify/regression)、雙平台 baseline 重生與逐 suite diff、linux docker 斷網全測。觸發時機:跑 baseline、驗收建置改動、兩平台 green 判準、檢查 baseline 新鮮度、重生 regression baseline 文件。
---

# eda-baseline — 統一 baseline workflow

**baseline = `docs/regression-baseline-<os>-<arch>.md` + 當時的 git commit,兩者合起來才是
對照基準。**「兩平台 green 才算 green」(darwin arm64 native + linux arm64 docker 斷網)。

## 一鍵入口:tools/baseline.sh

| 模式 | 做什麼 | 何時用 | 時長 |
|---|---|---|---|
| `report` | 只讀:兩平台 doc 的 git/結果/新鮮度(doc git 是否 HEAD 祖先) | session 開頭、commit 前檢查 | 秒級 |
| `local` | audit → verify → regression → 重生本平台 doc → 與 commit 版逐 suite diff | 改了 builder/tests/regression.sh、升級上游、重生 baseline | 約 20–40 分 |
| `linux` | `git archive HEAD` 同步測試樹 → docker 斷網全測(build→verify→regression→audit)→ doc 搬回 + 補 git sha | 兩平台判準、更新 linux baseline | 全量數小時 |

```bash
tools/baseline.sh report                      # 隨時可跑
tools/baseline.sh local                       # 需先有 output/stage(build 過)
BUILD_START=<comp> tools/baseline.sh linux    # 續建中斷的 docker 建置
```

## agent 硬則

- **`linux` 模式一律 `run_in_background`**(數小時);`local` 可前台但逾時上限 10 分鐘時
  也建議背景跑,完成後看最後的 `VERDICT:` 行。
- **`linux` 的測試樹絕不指向 darwin 建置樹**:預設 `/tmp/eda-linux-test`
  (`BASELINE_LINUX_TREE` 可覆寫),腳本用 `git archive HEAD` 同步 tracked 檔、保留
  `_builds/`/`output/` 供續建 — Linux ELF 汙染 macOS `_toolchain` 是既有事故(AGENTS 鐵則 4)。
- **退出碼即判準**:0 = GREEN;非 0 = 有 FAIL 或 suite 相對 commit 版翻壞(diff 段列出)。
- 動工前掃 `docs/pitfalls.md` 症狀索引;環境一律 bash + `source builder/common.sh`。

## 結果判讀

- baseline diff 三類:`+` 新增 suite / `-` 消失 suite / `!` 狀態翻轉。**PASS→FAIL 翻轉 = RED**,
  即使 verify/regression 各自全綠 — 表示 suite 集合悄悄退化(如 suite 清單萃取壞掉)。
- regression FAIL 且耗時 0s 幾乎都是 harness bug,不是工具 bug — 先看
  `_builds/regression-work/logs/<suite>.log`。
- SKIP 必須帶理由(環境缺依賴,如 bash<4 / 無 gawk);suite 總數變了要同步更新
  README/AGENTS.md 的計數表述(如「61 項」)。
- `local` 詳細 log:`_builds/baseline-work/{audit.log,verify.out,regression.out}`;
  `linux` 容器 log 由驅動端保留(test-linux-docker.sh 階段二輸出)。

## 完成判準(= AGENTS.md 驗收標準 1–3)

1. `tools/baseline.sh local` → `VERDICT: GREEN`(verify 全綠 + regression 0 FAIL + audit PASS)
2. `tools/baseline.sh linux` → 容器四段全過,linux doc 更新
3. 兩份 baseline doc 與 workflow 改動**同一批 commit**(doc 的 git 欄記當時 commit,
   下輪 diff 以它為對照基準)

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
| `proven` | **L1 儀器層**:全部 selftest(lesson-lint / plan-tests / dispatch / agentbench / taskpack-lint / ab.py check)+ 每 pack 正控(good → PASS)/ 負控(bad 或空目錄 → FAIL)抽樣;`--full` 全部題、`--selftest` 本層對照 | 每次迭代開始 / 收案前;儀器本身量不到時,smoke / regression 的數字不可信 | 約 2 分(2026-12-22 實測 1m46s:31 checks) |
| `local` | **proven** → audit → verify → regression → 重生本平台 doc → 與 commit 版逐 suite diff(L1 紅 → exit 4 不跑下層;`PROVEN=0` 跳過) | 改了 `builder/`、`tests/` 或 `tools/regression.sh`、升級上游、重生 baseline | 約 20–40 分 |
| `linux` | `git archive HEAD` 同步測試樹進標準 volume `eda-linux-u22gcc13`(ubuntu 22.04 + gcc-13,對齊公司落地機;`LINUX_TARGET=u24` 退回 24.04 舊基準)→ docker 斷網全測(build→verify→regression→audit)→ doc 搬回 + 補 git sha | 兩平台判準、更新 linux baseline | 約 1.5 小時(2026-12-17 實測 82 分:全量乾淨建置 + 三件套,`BUILD_NPROC=9`);`BUILD_START` 續建可中斷重來 |
| `linux-audit` | **快速容器煙囪(≈ 5 分)**:`git archive` 同步 → `verify-volume` → 容器內 `audit-offline.sh` 而已(不 build / verify / regression、不搬 doc);`LINUX_SRC_REF=WORKTREE` 可驗未 commit 的工作 | 新增 / 修改任何 audit 檢查或產生器之後、commit 之前 — host 綠不代表容器綠 | 約 5 分 |

```bash
tools/baseline.sh report                      # 隨時可跑
tools/baseline.sh proven                      # L1(預設每 pack 抽 1 題;--full 全部題)
tools/baseline.sh proven --selftest           # 本層對照:demo 綠 + good 換 bad 必紅
tools/baseline.sh local                       # 需先有 output/stage(build 過)
LINUX_SRC_REF=WORKTREE tools/baseline.sh linux-audit   # 容器 audit 煙囪(≈ 5 分;新 audit 檢查 / 產生器寫完先跑這個)
BUILD_NPROC=9 tools/baseline.sh linux         # 標準全測(必帶:容器預設 -j18 會撞 OrbStack
                                              #   VM 15.66GiB OOM,見 docs/pitfalls.md)
BUILD_START=<comp> BUILD_NPROC=9 tools/baseline.sh linux    # 續建中斷的 docker 建置
```

## 三層驗證階梯(docs/self-improve-plan-v2.md §2)

```
L1 proven(~2 分)   儀器本身量得到嗎?→ 紅 = 儀器壞了,下面兩層的數字不可信,不要跑
L2 smoke(~4.5 分)  tools/verify.sh 130 閘:工具鏈端到端健康
L3 regression(30+) tools/regression.sh 66 suite + ab.py sweep/diff + audit:跟 baseline 比有沒有變
```

由快到慢、上層紅就不跑下層;verifier / 判定層 / 任何閘一改,該層以下全部重跑。
Linux 容器端 `PHASES=proven`(預設全測序列 build → proven → verify → regression → audit)。

**L2 的閘有登錄表**(`tools/verify-gates.tsv`,`tools/verify-gates.sh capture` 動態捕獲):改了 `tools/verify.sh`
的任何 ok/run 閘 → 重捕登錄表,否則 verify 尾端斷言「閘數 ≠ 登錄表」直接紅(2026-12-22 實證攔到 130 vs 131);
phase 收尾跑 `tools/verify-gates.sh check`(跑 verify 一次,動態 + 靜態逐列比對,兩平台 130/130)。
`tools/plan-tests.sh` 的 `SMOKE=` 子集與 `docs/coverage.md` 覆蓋矩陣都從這張表衍生。

**建置的暖 / 冷口徑(2026-12-23,SDL4)**:builder 有「已建即跳過」marker(`stage/share/eda/components.d/<name>`,
指紋 = builder 腳本 + common.sh + tsv 列 + 來源 MANIFEST pin + patches + deps marker),暖重跑 = 秒級
(darwin 實測 **5 s / 60 skip**,前值 1820 s);`tools/build.sh --force` / `FORCE=<csv>` 重編;`--bless` 只用於
「stage 確由目前 builder / 來源建出」的暖採用。冷 = `tools/cold-build.sh`(只清組件建置目錄 + `_libs` + stage,
不清 `_builds/` 的 ledger 與長跑 log;舊食譜 `rm -rf _builds` 會把帳本一起刪)。**任何非 ONLY 的
`tools/build.sh` 一律經 `tools/eda-run.sh` 啟動**(marker 不全時它可能是 30 分鐘的冷建,不是秒級 — 2026-12-23
前景誤判成背景 job,帳本 L0063);判準全測不開 FORCE / ccache。

## agent 硬則

- **長跑一律掛 tmux**(`linux` 一個多小時、`local` 20–40 分):tmux 指令整段包 `bash -c '…'`
  (tmux 預設 zsh,直接 source common.sh 會炸),log 尾加 `EXIT=$?` 行;agent session 的背景 job
  會被 session 重啟殺掉(AGENTS.md)。完成後看最後的 `VERDICT:` 行。
- **`linux` 模式必帶 `BUILD_NPROC=9`**:不帶時容器內 `nproc=18`,openroad 大 TU 並行會被 kernel
  OOM kill(隨機、常在跑了一小時之後才炸);帶了只影響速度數字,不影響判準。
- **`linux` 的測試樹絕不指向 darwin 建置樹**:標準環境 = named volume `eda-linux-u22gcc13`
  (ubuntu 22.04 + gcc-13,映像 `oss-eda-ubuntu-prereq-u22gcc13:1`;`REBUILD_IMAGE=1` 或
  `bash .agents/skills/eda-linux-docker/make-u22gcc13-image.sh --force` 從頭重建映像;
  `LINUX_TARGET=u24` 退回 24.04 舊基準;`BASELINE_LINUX_VOLUME` 換名、
  `BASELINE_LINUX_TREE=<path>` 退回 bind —
  virtiofs 慢且 OrbStack 共享目錄有損毀事故,見 docs/pitfalls.md)。腳本用
  `git archive HEAD` 同步 tracked 檔(串流進容器解包,不落 macOS 盤)、保留
  `_builds/`/`output/` 供續建 — Linux ELF 汙染 macOS `_toolchain` 是既有事故(AGENTS 鐵則 4)。
- **磁碟治理(2026-12-14 使用者指示)**:**標準環境 volume 保留暖用**(每次全測不從頭
  浪費時間);非標準/ad-hoc volume(`BASELINE_LINUX_VOLUME` 指向別名)GREEN 後自動清,
  只留報告(baseline doc 已搬回 docs/ + 驅動端 log)。`KEEP_LINUX_TREE=1` 一律保留、
  `=0` 一律清。RED 時樹保留供診斷/續建(清理在 GREEN 判定後才發生)。ccache volume
  不清理 — 0.x GB 級,未變組件重建多為 cache hit。直接驅動 `test-linux-docker.sh` 的
  自訂流程,清理由驅動端自行負責(容器退出後先撈報告再 `docker volume rm <vol>`)。

### 迭代加速(linux 模式;判準全測不適用)

- `BUILD_START=<comp> tools/baseline.sh linux` — 暖 volume 續建(全量乾淨建置數小時,
  續建單組件後續鏈數分鐘級)
- `USE_CCACHE=1 tools/baseline.sh linux` — 開 ccache(volume `eda-linux-ccache`,cc/c++/gcc/g++
  masquerade;**判準全測勿開**,baseline「乾淨全量建置」語意要保留)
- 細粒度迭代直接驅動 `tools/test-linux-docker.sh`(注意:標準映像要明確給 —
  `IMAGE=ubuntu:22.04 STAGED=oss-eda-ubuntu-prereq-u22gcc13:1`,不給會用 24.04 預設、
  ABI 與標準樹不符):`IMAGE=ubuntu:22.04 STAGED=oss-eda-ubuntu-prereq-u22gcc13:1
  PHASES=build BUILD_ONLY=<comp> WORKDIR=volume:eda-linux-u22gcc13
  tools/test-linux-docker.sh`(只跑建置段單組件)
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
3. 兩份 baseline doc 與 workflow 改動**同一批 commit**(doc 的 git 欄記當時 commit, (*2026-12-14 制度化:`docs/baseline-metrics.md` §2;閘:`tools/baseline.sh report` 新鮮度*)
   下輪 diff 以它為對照基準)

## 長跑與 resume 協定(2026-12-21 起,細節見 `eda-long-run-protocol`)

- 啟動只用 `tools/eda-run.sh <what> <cmd...>`(tmux + 單一 log + `EXIT=` 標記 + ledger);
  resume / 開工第一步 `tools/eda-resume.sh`(exit 3 = 有工作在跑,不得重啟)。
- 要驗未 commit 的工作:`LINUX_SRC_REF=WORKTREE tools/baseline.sh linux`(暫存 index 快照;
  預設 HEAD 會把 in-flight 檔案覆蓋回 commit 版 = 測錯樹)。
- `baseline.sh linux` 現在同步後自動補 submodule mirror 並做消費端驗證
  (`tools/tree-snapshot.sh seed-volume` / `verify-volume`:0 AppleDouble、mirror 齊、in-flight 雜湊一致)。
- doc git 欄帶 `(HEAD+worktree +wt:<tree>)` 註記時,代表測的是未 commit 的工作樹。

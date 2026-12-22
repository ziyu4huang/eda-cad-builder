# 交接文件 — 2026-12-21 晚(Linux 冷建置失敗復盤 → 長跑協定落地後)

> 給下一位接手的人 / agent(任何 harness 皆可)。先讀這份,再讀 [AGENTS.md](../AGENTS.md)、
> skill `.agents/skills/eda-long-run-protocol/`。文件與程式碼衝突時以程式碼與 `git log` 為準。
> 本檔每次交接整份覆寫(不累積歷史版);上一版在 commit `e5cd436ba` 的工作樹。

## 0. 執行中工作

**無。** 本檔寫入時 `tools/eda-resume.sh` = idle;ledger 最近一筆 = `linux-final FINISH 0`。
接手第一件事仍是跑 `tools/eda-resume.sh`(規則見 skill `eda-long-run-protocol`)。

本輪 run 紀錄(全部有 EXIT 行 + ledger):

| what | 結果 |
|---|---|
| `linux-cold`(12/21 19:46,`BUILD_START=slang`)| slang 起 4 組件建好 → verify 128/2 FAIL(VerilogEval `\d`)|
| `linux-cold2` / `linux-cold3` | 被 `verify-volume` 擋下(29 個 `._*` 來自 mirror 內 tarball;啟動後改樹)|
| `linux-cold4`(verify+regression+audit)| verify **130/0**、regression **66 PASS/0 FAIL/0 SKIP**、audit 在 mktemp 炸 → 修 |
| `linux-audit2`(audit)| GREEN、EXIT=0(但 doc 是舊的 — 分段跑覆蓋,見 pitfalls)|
| **`linux-final`(regression+audit 同輪)** | **66 PASS / 0 FAIL / 0 SKIP、audit 綠、doc 搬回、VERDICT GREEN、EXIT=0** |
| `slang-darwin`(`ONLY=slang`)| EXIT=0(108 s)|
| `verify-darwin`(全量 `tools/verify.sh`)| **130 pass / 0 fail**、EXIT=0 |

## 1. 一句話現況

12/20 的 Linux 冷建置在 `slang` 失敗(multiarch 路徑),**放 21 小時沒人發現**;本輪找出根因、
修 builder、把 7 類失誤全部變成可執行閘(`tools/eda-run.sh` / `eda-resume.sh` / `tree-snapshot.sh`、
新 skill `eda-long-run-protocol`、pitfalls 8 條),並以正規驅動續跑 Linux 全測(結果見 §3)。
agent 面其他狀態不變:無 agent 在跑、orfs-tune 工作仍未 commit(`main` @ `e5cd436ba` + 3 改 + taskpack)。

## 2. repo 層狀態(全部未 commit — 使用者裁決何時 commit)

| 檔案 | 變更 |
|---|---|
| `builder/slang.sh` | `find build/lib -maxdepth 2`(Ubuntu multiarch:`build/lib/aarch64-linux-gnu/`)|
| `tools/baseline.sh` | 新 `LINUX_SRC_REF=WORKTREE`(暫存 index 快照 tree;doc git 欄帶 `(HEAD+worktree +wt:…)`);volume 同步改走 `tree-snapshot.sh seed-volume` + `verify-volume` |
| `tools/eda-run.sh`(新)| 長跑唯一啟動器:tmux、單一 log、`EXIT=`、ledger;session 已存在則拒絕(負控實測 exit 2)|
| `tools/eda-resume.sh`(新)| 開工第一步:ledger → tmux → docker → EXIT 行;有工作在跑 exit 3(實測)|
| `tools/tree-snapshot.sh`(新)| `tree`(快照不動 git)/ `sync-volume` / `seed-volume`(mirror + `COPYFILE_DISABLE=1 --no-xattrs`)/ `verify-volume`(消費端 fail-closed)|
| `.agents/skills/eda-long-run-protocol/`(新)| 10 條鐵則 + 標準動線 + 收尾復盤 + 失誤分類;`agent-profile.md` = DSH 設定檔 |
| `eda-baseline` / `eda-linux-docker` SKILL.md | 各加一節指向協定 |
| `docs/pitfalls.md` | 修正 #312(darwin-only 假設,補 verified-on)+ 7 條新坑(各附閘名)|
| `AGENTS.md` | 長跑段加協定指引 |
| `builder/pdk-sky130.sh` | 解 platform tarball 加 `--exclude='._*'` + 解後清除(F12)|
| `tools/agentbench/taskpack/verilogeval/*/task.yaml`(310)+ `verilogeval_transcribe.py` | `expect` `\d+` → `[0-9]+`(F11)|
| `tools/agentbench/verifiers/sim-iverilog.sh` | `AB_EXPECT_NORM` 防禦性正規化(F11)|
| `tools/agentbench/taskpack_lint.py` | 新 E8:expect 必為 POSIX ERE(首跑抓 310)|
| `tools/audit-offline.sh` / `tools/taskpack-lint.sh` | 可攜 mktemp;lint 入口自帶 stage `LD_LIBRARY_PATH`(F13)|
| `docs/regression-baseline-linux-arm64.md` | 12-21 重生:66 PASS / 0 FAIL(git 欄 `e5cd436ba` = HEAD+worktree)|
| 使用者 in-flight(非本輪)| `tools/agentbench/ab.py`、`orfs_tune_verifier.py`、`verifiers/orfs-tune.sh`、`taskpack/sky130/riscv32i-tune-slack/` |

## 3. 驗收(2026-12-21 21:25 全部成立)

| 項目 | 狀態 |
|---|---|
| Linux u22gcc13 build(slang 起 4 組件,冷建續跑)| ✅ `_builds/linux-cold-20261221-194600.log` |
| Linux verify **130 / 0 / 0** | ✅ 同上 |
| Linux regression **66 PASS / 0 FAIL / 0 SKIP / 0 NOTRUN** | ✅ `_builds/linux-final-20261221-*.log`;doc `docs/regression-baseline-linux-arm64.md`(2026-12-21,git `e5cd436ba` = HEAD+worktree,`baseline.sh report` = fresh)|
| Linux audit(零網路 / vendor / patch 重放 / taskpack-lint E1–E8 / 無可重建檔)| ✅ |
| darwin:`ONLY=slang` 重建 | ✅ EXIT=0 |
| darwin:`tools/verify.sh` **130 pass / 0 fail** | ✅ `_builds/verify-darwin-*.log` |
| darwin host audit | ✅ EXIT=0(34 PASS)|
| volume 消費端驗證 | ✅ AppleDouble 0、mirror 3 齊、in-flight 363 檔雜湊一致 |
| host git 狀態 | ✅ `main`、無 stash、無暫存分支;所有變更未 commit(§2)|
| resume / 啟動器演練 | ✅ 有工作在跑:eda-run exit 2、eda-resume exit 3 |
| **未做**:darwin `regression.sh` 全量(本輪未改任何 darwin 建置路徑以外的行為;slang 改動已由 ONLY=slang + 全量 verify 覆蓋)| 下次 `baseline.sh local` 一併跑 |

測的樹 = `main` @ `e5cd436ba` + 未 commit 工作樹(含使用者的 orfs-tune in-flight 與本輪全部改動;snapshot tree `c25434348`)。
orfs-sky130 / rtlbenchls / cvdp / netlistbench 等 agentbench verifier 閘在兩平台都過。

## 4. 這一輪的復盤(失誤 → 根因 → 攔住它的閘)

| # | 症狀 | 根因 | 閘 |
|---|---|---|---|
| F1 | volume 74 個 `._*`(首輪 252,166)| 已知坑只修主樹沒遷移到 tar 步驟;macOS `tar -tf` 假綠燈(看 0、GNU tar 看 73)| `seed-volume` 固定帶 `COPYFILE_DISABLE=1`;`verify-volume` 消費端檢查 |
| F2 | 把未 commit 工作 commit 到暫存分支 | 不知暫存 index 作法 | `tree-snapshot.sh tree`;`LINUX_SRC_REF=WORKTREE` |
| F3 | 巢狀 `bash -c` 引號炸兩次 | 工具保真 | 協定規則 8;`eda-run.sh` 用 `.cmd` 檔 |
| F4 | 手拼 tmux(雙 `$(date)`)、繞過 `baseline.sh linux` | 沒有正規啟動器 | `eda-run.sh` |
| F5 | EXIT=1 放 21 h;resume 差點重啟 | 沒有 resume 協定;狀態只在 context | `eda-resume.sh` + ledger + 本檔 §0 |
| F6 | slang 只在 Linux 炸 | pitfall #312 把 darwin 路徑寫成通則 | `-maxdepth 2`;pitfall 加 verified-on |
| F7 | 未限流的 diff 灌 150 行進 context | 紀律 | 規則 9 |
| F8(新發現)| `baseline.sh linux` 在全新 volume 上 mirror 全空、且 HEAD 同步會覆蓋 in-flight 檔 | 驅動沒有 seed / 快照步驟 | `seed-volume` 內建進驅動;`verify-volume` 比雜湊 |
| F9(新發現)| DSH 設定檔還原時整檔覆蓋,5 個 entry 消失、reasoning 變 low | 還原不用 diff | `agent-profile.md`:備份 + YAML 驗證 + diff 還原 |
| F10(本輪自踩)| `eda-resume.sh` 把執行中的 session 標成 INTERRUPTED | 未完 ledger 判定沒排除活 session | 已修(執行中者跳過);寫工具也要跑「正在跑」的正控 |
| F11 | VerilogEval good 解在 Linux 全 FAIL(sim 卻 Mismatches: 0;stub 也 FAIL = 鑑別力 0)| task.yaml `expect` 用 `\d`(BSD grep 延伸),GNU grep -E 不認;310 題 + 產生器 | 資料/產生器改 `[0-9]+`;verifier 防禦性正規化;**閘:taskpack-lint E8(首跑抓 310)** |
| F12 | stage 內 29 個 `._*`(主機 find 卻 0)| mirror 內 tarball 帶 AppleDouble 成員;bsdtar 悄悄併回、GNU tar 長出檔 | `pdk-sky130.sh` 解 bundle `--exclude='._*'`;**閘:verify-volume(就是它抓到的)** |
| F13 | audit 在 Linux 炸 `mktemp: too few X's` 與 taskpack-lint rc=127 | BSD-only `mktemp -t`;audit 沒帶 stage `LD_LIBRARY_PATH`(macOS @rpath 不需要)| 可攜 mktemp;lint 入口自帶 LD_LIBRARY_PATH |
| F14 | 分段跑後「搬回 doc」是 12-19 舊檔,看起來全綠 | 每輪 `git archive` 同步覆蓋容器內生成的 doc | regression + 搬回同輪(`linux-final`);skill 規則 11 |
| F15(本輪自踩 ×2)| 啟動後改工作樹 → verify-volume 判不一致中止 | 剛寫完規則 12 就踩 | 閘有效;收尾整輪重跑 |
| F16(本輪自踩,多次)| 工具呼叫內巢狀引號 → 程式碼不解析 / 指令 0 效果 | 規則 8 | 改以腳本檔(`/tmp/*.sh` + `bash -s`)後零失敗 — 規則有效 |

**核心結論**:12/20 的模型 reasoning 已是 high,失誤照樣發生 → 瓶頸不是推理深度,是教訓只在文字裡。
設定值 1.2x;可執行閘 + 協定才是 10x(完整提案:`_builds/proposals/eda-knowledge-harden-10x.html`)。

## 5. 一定要知道的事

- **開工第一步 `tools/eda-resume.sh`、啟動只用 `tools/eda-run.sh`**;要驗未 commit 工作必用 `LINUX_SRC_REF=WORKTREE`。
- **macOS 的 tar 驗證不可信**(bsdtar 隱藏 `._*`);一律消費端驗。
- 正在執行的 `baseline.sh` / `test-linux-docker.sh` 不編輯(host 端 bash 分塊讀檔);docs / skills 可改。
- DSH 設定檔改動備份:`~/.dsh/profiles/desktop/cordis.patch.yml.bak-before-profile-20261221-194907`。
- 沿用:可重建檔不進 git(audit 閘)、squash 慣例、`_builds` 保留、量法陷阱、agent 鐵律(見 pitfalls)。

## 6. 環境重現要點

- 一律 bash;工具在 `$STAGE_ROOT/bin`;容器內 `ab.py` 帶 `LD_LIBRARY_PATH=/work/output/stage/lib`;Linux 全測 `BUILD_NPROC=9`。
- 標準樹 volume `eda-linux-u22gcc13` 現為「12/20 冷建 + 本輪續建」的暖樹;判準全測不開 ccache。
- 新 clone 後 `git submodule update --init vendor/external/{klayout,sky130,cvdp-heavy}`(seed-volume 需要主機有 mirror)。

## 7. 待辦與待決策

| # | 項目 | 說明 | 狀態 |
|---|---|---|---|
| 1 | commit 本輪改動 | §2 全部未 commit(331 檔:310 為 VerilogEval expect 修正)。建議拆兩筆:① `bench: VerilogEval expect → POSIX ERE + lint E8`(310 task.yaml + transcriber + lint + verifier)② `tools: long-run protocol, linux cold-rebuild fixes + skills`。orfs-tune in-flight 是否一起 commit 由你定 | **待你決定** |
| 2 | orfs-tune 原型接線 | 上一版 §0b 的裁決仍待定(閾值 / 正負控 / verify 時間)| 待裁決 |
| 3 | 執行計畫步驤 ④ 收尾 | 兩個 run 結束 → 填 §3 → `tools/baseline.sh local`?(本輪未改 darwin 建置路徑以外的東西;slang 改動由 `ONLY=slang` 驗)| 進行中 |
| 4 | `tools/verify.sh` 的 128/130 表述 | AGENTS 命令段仍寫 128 項、驗收段寫 130 — 以實際計數統一 | 小修 |
| 5 | 舊待辦沿用 | runner sc 範本修法、feedback 判定時機語義、toolloop-5、ADB/RTLLM、`output/` 舊 tarball | 同上一版 |

非本 repo 範圍備查:`~/.zcode/worktrees/6217`(jmcomic-downloader 殘留),未動。
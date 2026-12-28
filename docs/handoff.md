# 交接文件 — 2026-12-25 晚(v2 SDL0–SDL4 + 債清理落地;SDL5 a1 全量 268 / 268 收案 = 181 PASS / 87 FAIL;a2 第二輪 45 收 20 翻轉;六次配額 429 停派,22:30 停派待探針)

> 給下一位接手的人 / agent(任何 harness 皆可)。先讀這份,再讀 [AGENTS.md](../AGENTS.md)、
> skill `.agents/skills/eda-long-run-protocol/`、計畫 [self-improve-plan-v2.md](self-improve-plan-v2.md)。
> 文件與程式碼衝突時以程式碼與 `git log` 為準。本檔每次交接整份覆寫(不累積歷史版)。

## 0. 執行中工作

**repo-family plan Step 3+4 已完成(2026-12-27,lead session;計畫 + 執行 log = [repo-family-plan.md](repo-family-plan.md) §3 / §7)**:
relative submodule URLs、`sky130 → pdk-sky130` 更名、pin bump(pdk-sky130 `2d032c6` / klayout `8a26432` / cvdp-heavy `655da94`)、
`docs/external-repos.md` §0b(家族規範)、`tools/submodule-lint.sh`。兩平台 GREEN:darwin `baseline-local` 139/0 · 66/0/2 SKIP;
Linux `linux-step34c` 139/0 · 68/0/0 + 容器 audit rc=0。途中修掉兩個**既有**的 Linux 假紅:登錄表缺 Linux 變體列
(L0098;12-24 的「138 列」就是它)、coverage-gen 的 awk 走訪順序 + lint 假設容器有 git(L0099)。
**iteration 2 Block A–E + F7/F10 已完成並 push(2026-12-28 08:40,lead;計畫 / 執行 log = [iteration2-plan.md](iteration2-plan.md))**:
A1 verify 判決行 · A2 `tools/baseline.sh linux-audit`(≈ 1 分;對 F2 commit 必紅)· A3 regression 進度行 · A5 `tools/container-sh.sh` ·
A6 `verify-gates.sh platform-rows` · A4 兩平台 doc 在 `3e0ec85b3`/本 commit fresh。Step 5:pdk-ihp submodule `d16ebbd`、
`tools/ihp-integrity.sh`(2 閘 + 負控 5)、pdk-ihp README consumers 表、登錄表 142 列。兩平台 GREEN:darwin verify 141/0 · 66/0/2 SKIP;
Linux verify 141/0 · 68/0/0 · 容器 audit 全綠。C 交接簡報 = [handoff-rust-iteration2.md](handoff-rust-iteration2.md)(rust session 套用);E CI = `tools/ci-contract.sh`
(`.github/workflows/offline-contract.yml`,ubuntu + macos,首輪綠、負控紅)。D 已做(`cvdp-heavy → bench-cvdp-heavy`;rule 2 = 路徑 = repo 名去前綴,klayout 為允許的舊名)、F7 / F10 已做。
**未做**:F9 GitHub org 搬移(需要目標 org 名稱)、rust 端套用交接簡報。發現:`make_cvdp_agentic_taskpack.sh --check`
在 main 上本來就紅(1596 不符,與更名無關)→ L0102 debt。
本樹同時有其他 session 的未 commit 工作(dsh-plugins/*、tb/、*.out)— 不屬於本工作,未動。接手第一件事仍是跑 `tools/eda-resume.sh`。

**SDL5 續跑中**:配額 429(全部 agent 同時死;配額視窗耗盡,不是傳輸;w7 14:53–15:54 才連派 12 題全交付)已六次停派:16:02、21:55、04:21、23:26、14:12(各殺 3 個)、**22:30**(a2 期間,殺 2);
每次停派後等 ≥ 3h 再派 1 題探針(19:17 → 4.5 分落檔;01:38 → 70 秒落檔;19:03 → 7.5 分落檔;**09:18 → 2 分 46 秒落檔;**17:43 → 7 分落 DONE**;22:30 停派 → ≥ 01:30 探針)→ 續派(並發 ≤ 3,**槽位一空即補派**)。主 session 自己在 12-25 05:28 的續跑輪也空轉(模型呼叫無產出,09:16 才恢復)— 探針失敗就再等,不要連燒。
健康窗長度實測 ≈ 2h40m–4h54m(19:17–21:53 38 派、01:38–04:18 64 派、19:03–23:16 63 派、09:18–14:12 73 派,皆零死亡)— 由總用量決定,只能事後量。
截至 12-25 18:40:**a1 全量 268 / 268 收案**(**181 PASS / 87 FAIL** = 79 tb-fail + 7 timeout + 1 compile-error);a1 派工 295(配額 429 15、並發 429 3、TRANSPORT 9);**a2 第二輪 18:38 起跑**(87 件各派 1 次;任務書 = a1 版 + 逐字 feedback.md + `prev/`,`agent-prep.sh PREV=<a1 solution>`;**截至 22:30:47 派 / 45 收 = 20 翻轉 / 25 仍 FAIL**;hebbian_rule_0017、hill_cipher_0001 被 22:30 停派殺 → 需重備 `agent-prep.sh … a2 <feedback.md>`(PREV=)再派;待派清單 `bash _builds/sdl5/a2-next.sh N`,批量備料 `_builds/sdl5/a2-prep-all.sh`;任務書兩條新規則 19:47 / 20:55 已 commit,未派出的 a2 目錄已重備);
**TB 過度指定**是 w14 起最大的零分子型:11/79 tb-fail 的隱藏 TB 探測公開規格沒宣告的內部名(`contains no child object named …`)或斷言內部 FSM 編碼 — public-only 下不可解,a2 也救不了(報告 §13.2)。
任務書 w15 起改「timescale 跟 public/ 既有檔案慣例走」(舊條文「統一 1ns/1ns」讓電梯兩題撞官方 lint TIMESCALEMOD,L0084);w16 12:33 起加「自寫 TB 有 FAIL 必以 `$fatal` 收尾」(`sim — OK` 只看 vvp rc,L0087)。
**平行 session 警告**:同一工作樹有使用者的 I2C / ORFS session 在寫 `docs/handoff.md §7`、`docs/lessons.tsv L0073–L0082`、`docs/pitfalls.md` I2C 節、verify gates 131–139(未 commit)— 不可 commit、不可 revert;SDL5 的 lesson id 已用到 **L0087**(下一個 = **L0088**;候選 = 禁 glob tools/agentbench/、保留起始碼內部名、timeout 三分類 — a2 收完 retro 一次入帳);commit 共用檔只 stage 自己的 hunk(`_builds/sdl5/commit-shared.sh "<path> ^@@ -N,M " …`:`git diff -U0` 逐 hunk 過濾 + `git apply --cached --unidiff-zero`;使用者 hunk 表頭先用 `git diff -U0 HEAD -- <f> | grep ^@@` 重列)。
五個「重複死亡」題重派 **5/5 交付**(4 次死的 16qam_0006 一跑即 PASS)→ 中午的死亡是 provider 侧事件。
流程:每題派工前 `tools/agentbench/sdl5-dispatch-log.sh <task>`(waves + 帳本 redispatch 列);收案 `agent-collect.sh`(洩漏稽核已改 `--strict-no-public`,L0071);
每輪 `tools/agentbench/sdl5-status.sh collect` 掃 DONE(越界檢查的使用者白名單在 `_builds/sdl5/user-wip.txt`);量測零差 `tools/agentbench/sdl5-reverify.sh`(51 交付 ZERO-DIFF;timeout 題各付 300s)。
**使用者平行工作(不可動、不可 commit)**:`AGENTS.md`、`docs/benchmark-collect-plan.md`、`tests/i2c/`、`tests/orfs/i2c-sv|xls/`、`builder/orfs.sh`、`tools/verify.sh`、`tools/regression.sh`、`tests/orfs/lvs_prep.py`(I2C / ORFS in-flight)。

本輪 run 紀錄(ledger 全有;全部經 `tools/eda-run.sh`):

| what | 結果 |
|---|---|
| `verify-sdl0`(全量 verify)| **130 / 0 / 0**、EXIT=0 |
| `audit-sdl0-final2` | **35 PASS**、EXIT=0(新閘「教訓帳本契約」)|
| `audit-e15-negctl`(負控)| 帳本截 36 列 vs HEAD 48 → E15 → **EXIT=1**(如預期)|
| `linux-audit-sdl0`(PHASES=audit)| **32 PASS**、VERDICT GREEN、EXIT=0(mawk + bash 5)|
| `linux-proven-sdl1`(PHASES=proven,WORKTREE)| **31 checks / 27 ok / 0 unexpected / 1 skip(無 bun)/ 3 notrun**、GREEN、EXIT=0、1m31s |
| **`baseline-local-sdl1`(全階梯)** | **[0/3] proven 31/28/0/3 → [1/3] audit PASS → [2/3] verify 130/0/0 → [3/3] regression 64 PASS / 0 FAIL / 2 SKIP,suite diff vs commit 版零差 → VERDICT GREEN、EXIT=0**(regression 1563s)|

## 1. 一句話現況

v2 計畫經使用者裁決(D1–D8 全照建議)並開跑:**SDL0** 教訓帳本(`docs/lessons.tsv` 52 列 + lint E1–E15 + 收尾進料)
、**SDL1** proven 層(`tools/baseline.sh proven`;`local` 的 [0/3];容器 `PHASES=proven`)與 **SDL2** 結構 I(閘登錄表
`tools/verify-gates.tsv` + verify 尾端漂移斷言、`plan-tests.sh` 的 `SMOKE=`、`docs/coverage.md` 覆蓋矩陣、`tools/skill-lint.sh`)
、**SDL3** skill 發展(9 支 skill 全綠)都已落地;SDL0/1 以全階梯 `baseline.sh local` GREEN 收尾,SDL2 兩平台登錄表零差,SDL3 每支 skill 正負控由主 session 重驗。**SDL4** 落地(暖全量 **1820s → 5s**;冷同組件集不變),四筆債清理落地(L0021 / L0053 / L0061 / L0063 → tool)。**SDL5 = 使用者 2026-12-23 裁決「just do it」→ 已開跑**:runner = `tools/agentbench/agent-prep.sh` / `agent-collect.sh` / `sdl5-status.sh`,DSH 子代理每題只看 public/;**121 / 268 收案 = PASS 88 / FAIL 33(30 tb-fail + 3 timeout)、LEAK 0、harness-error 0**(探針報告 §13;里程碑已入 baseline-metrics ⑤ + §6);失效 = 中午 TRANSPORT 死 9 + 並發 429 3 + **配額 429 ×9**(16:02 / 21:55 / 04:21 三次全部 agent 同時死 → 停派,各等 ≥ 3h 後探針重啟);健康窗內 19:17–21:53 38 派 38 交付、01:38–04:18 64 派 64 交付;19:03 探針活後 w15 續跑;目標 `goal-cacabe54` 保持 active。

## 2. repo 層狀態

| 狀態 | 內容 |
|---|---|
| 已 commit(12-22)| `921497cf6` VerilogEval ERE + lint E8 · `633a7f6ab` 長跑協定 + Linux 冷建修法 · `2aca5232d` orfs-tune WIP(unwired;可單筆 revert)· `c7f039f9d` plan v2 · `14dce92f7` + `bc3b6aa71` **SDL0** · SDL1 commit(`97e08e889`)· SDL2 `9baa85135` + `0ec4cfc99` · SDL3 `779bf1632` + 追修 `cdf3676d3` · SDL4 commit(主題 `loop: SDL4`)|
| in-flight | 無 |

## 3. 驗證(2026-12-22)

| 項目 | 狀態 |
|---|---|
| L1 proven(darwin / linux 容器)| ✅ 31 checks / 0 unexpected ×2;1m46s / 1m31s |
| L1 負控 ×2 | ✅ `proven --selftest`(demo good→bad → rc 1);階梯:L1 紅 → `baseline.sh local` **exit 4** 不跑下層 |
| darwin `tools/verify.sh` **130 / 0 / 0** | ✅(全階梯 [2/3])|
| darwin `tools/regression.sh` **64 / 0 / 2** | ✅ 全階梯 [3/3];doc 重生(`docs/regression-baseline-darwin-arm64.md`,git `bc3b6aa71`),與 commit 版 suite 零差 |
| darwin audit | ✅ 35 PASS(教訓帳本契約含 `--min-rows` HEAD 下限)|
| Linux audit / proven | ✅ 見 §0 |
| 教訓帳本 | 57 列 = landed 47 / open 0 / debt 10;`lesson-lint --selftest` 12 / 12 |
| **SDL2 閘登錄表** | ✅ `tools/verify-gates.tsv` 131 列 = 每平台 130;`compare` 零差(darwin 130 / linux 130,linux 捕獲經 `PHASES=verify VERIFY_GATE_LOG=/work/_builds/gates-linux.log`);verify.sh 尾端斷言實證攔截(130 vs 131);`static` 120 呼叫點齊 |
| **SDL2 收尾:Linux verify(登錄表斷言開啟)** | ✅ `linux-verify-sdl2`(PHASES=verify,HEAD `9baa85135`)130 / 0 / 0、VERDICT GREEN、EXIT=0 — 平台感知計數 130 ≡ 130,無漂移行;darwin `verify-gates.sh check` OK(130 / 130 動態 + 120 呼叫點靜態)|
| **SDL3 skills(9 支)** | ✅ `tools/skill-lint.sh` 9 / 9、selftest 7 / 7(含圍欄盲點負控);新 skill 正控:`PROVEN_PACKS=sky130 … proven --only controls` good PASS(32s)/ neg FAIL;`PROVEN_PACKS=demo … --sample 4` 8 / 8 ok;負控(主 session 重驗):白名單外 config → `FAIL(orfs-sky130=FAIL)` rc 1、cocotb2-demo good→bad → `FAIL(cocotb2=FAIL)` rc 1 |
| **SDL2 skill-lint / coverage / SMOKE=** | ✅ skill-lint selftest 6 / 6、5 支 skill PASS(28 條規則補引證);coverage.md 與產生器零差;plan-tests selftest 15 / 15;負控:coverage 過期 → rc 1、假呼叫點 → rc 1 |
| Linux verify / regression 全測 | 本輪未跑(未動工具鏈 / 建置路徑;上輪 130/0 + 66/0/0 沿用;下次 `baseline.sh linux` 全測時預設序列已含 proven)|

## 4. 這一輪的復盤(全部已進帳本;收尾改用 `tools/eda-retro.sh`)

| id | 症狀 | 根因 | 落點 |
|---|---|---|---|
| L0044 | BSD awk 把 regex literal 裡的 `#` 當註解 | 工具差異 | tool:`lesson-lint.sh`(regex 字串形;selftest 首跑抓到)|
| L0045→L0046 | bash 3.2 `"「$desc」"` 吞 byte — **舊坑 #291 復發** | 多位元組變數名 | 原列 pitfall 沒攔住 → 升級 tool(selftest 正控走過該行)|
| L0047 | `eda-run.sh … \| head -2` rc=141 — **舊坑 #214 復發** | 啟動器資訊行未對 SIGPIPE 自保 | tool:`eda-run.sh` tmux 啟動後 `trap '' PIPE` |
| L0048 | 一行 awk 清空帳本;0 列帳本 lint 綠 | 就地改寫 + lint 無下限 | tool:`lesson-lint --min-rows`(E15;audit 以 HEAD 列數為下限)|
| L0049 | proven.sh 第一個負控 rc≠0 後無聲結束 | `source common.sh` 帶入 `set -e` | tool:`set +e`;AGENTS 環段已註明 |
| L0050 | 同一行 `local` 右邊讀不到左邊(bash 3.2)| 展開順序 | tool:分行宣告 |
| L0051 | floorset / fveval 正控 0 秒 FAIL | 自備解檔名 ≠ validity 字面檔名 | tool:`proven.sh stage_solution`(由 task.yaml validity 推檔名)|
| L0052(debt)| verify.sh 手拼 good 暫存塊與 stage_solution 重複 | 知識散在三處 | SDL2 ① 登錄表收編 |

## 5. 一定要知道的事

- **三層階梯**:L1 `tools/baseline.sh proven`(~2 分)→ L2 verify(~4.5 分)→ L3 regression(~26 分)+ audit;
  `tools/baseline.sh local` 一鍵跑完([0/3] 紅 → exit 4 不跑下層;`PROVEN=0` 跳過;`PROVEN_SAMPLE=N` 抽樣數)。
- **收尾一律 `tools/eda-retro.sh`** → `--write` 進 `docs/lessons.tsv` → `open` = 0 才 commit(audit 把關;
  帳本列數不得少於 HEAD)。同一 `root_cause` 復發請逐字重用(E13 擋「再用文字標 landed」)。
- `source builder/common.sh` 會開 **`-e`**:要記錄失敗後繼續的腳本自行 `set +e`。
- bash 3.2:變數後緊接中文字元一律 `${var}`;同一行 `local` 不互引;BSD awk 的 regex 一律字串形。
- 開工第一步 `tools/eda-resume.sh`、啟動只用 `tools/eda-run.sh`(現在對 `| head` 免疫);驗未 commit 工作 `LINUX_SRC_REF=WORKTREE`。
- 容器內 `ab.py` 帶 `LD_LIBRARY_PATH=/work/output/stage/lib`;Linux 全測 `BUILD_NPROC=9`;預設 PHASES 已含 proven。
- macOS 的 tar 驗證不可信;一律消費端驗。正在執行的 `baseline.sh` / `test-linux-docker.sh` 不編輯。
- OpenViking(127.0.0.1:1933)不可達;歷史以 repo 文件為主,迴圈不依賴它。
- DSH 設定檔備份:`~/.dsh/profiles/desktop/cordis.patch.yml.bak-before-profile-20261221-194907`。

## 6. 待辦與待決策

| # | 項目 | 說明 | 狀態 |
|---|---|---|---|
| 1 | **SDL5 續跑** | 每輪開工:`tools/agentbench/sdl5-status.sh 3` 眺望;**停派後重啟先派 1 題探針**(`tools/agentbench/agent-prep.sh` + 子代理),**5 分內有落檔才續派**;並發 ≤ 3(並發 429 在 4–6 出現);**配額 429(全部 agent 同時死)→ 停派不燒重試,等 ≥ 3h 再探針**(實測健康窗 ≈ 2h40m–4h54m 一輪);收案只對有 DONE 的目錄(`agent-collect.sh` 無 DONE 即拒);每波 `tools/agentbench/sdl5-status.sh collect` 掃描 + 越界檢查;state = `_builds/sdl5/ledger.tsv`、`tasks.txt`(下一個未派 = 第一個沒有工作目錄的行);分數入探針報告 §13(不可與 §8–§12 比較)| **a2 續跑中(w18;22:30 第六次停派 → ≥ 01:30 探針;剩 42 = 2 重備 + 40 待派;並發 ≤ 3)** |
| 0 | **SDL4 驗收證據** | 冷建 `tools/cold-build.sh` **2233s**(60 / 60、60 markers);冷建後全階梯 `baseline.sh local`:L1 proven 31 / 28 / 0 / 3 → audit → verify **130 / 0 / 0** → regression(見 ledger `sdl4-ladder`);暖全量 **5s**;負控:改 builder 一行 → 重編、弄髒 dep marker(expat)→ 依賴者 klayout 重編、FORCE=1 → 重編;Linux 容器 `BUILD_ONLY=bzip2 PHASES=build` 兩次:建(1s)→ skip。冷建兩樣本 **2233s / 2245s**(各 60 / 60):對 58 組件基線 2121s 名目 +5.3% / +5.8%,**扣除基線後新增的 slang + fftw(145–146s)後原 58 組件 = 2087s / 2100s(−1.6% / −1.0%)**→ 同組件集冷建不變;指紋機制 5s = 0.2%;第二次冷建 stage verify 130 / 0 / 0(`sdl4-cold2`)|
| 1a | SDL3 殘餘 | L0061(負控壞例沒建出來 → debt);子代理回報的 verify.sh L286 `vvp … | grep -q` 管線寫法(鐵則 5 變體,verify.sh 自身)— 候選 SDL4 / 下輪 | 排隊 |
| 1b | SDL2 殘餘債 | L0053 negctl 逐閘盤點(登錄表加 negctl 欄);L0052 verify.sh 手拼暫存塊 ↔ `stage_solution` 收編;README 的「N 項」表述改引用 `tools/verify-gates.sh count` | 排隊 |
| 2 | SDL4 builder skip 閘 | `eda-lesson-intake`、`eda-skill-authoring`、`eda-rtl2gds`、`eda-sim-tb`;走 eda-dispatch | 排隊 |
| 3 | orfs-tune 原型接線 | 閾值 / 正負控 / verify 時間待裁決(WIP `2aca5232d`)| 待裁決 |
| 4 | Linux 全測(`baseline.sh linux`)| 下次動工具鏈 / 建置路徑時跑;預設序列已含 proven | 視需要 |
| 5 | 舊待辦沿用 | runner sc 範本修法、feedback 判定時機語義、toolloop-5、ADB/RTLLM、`output/` 舊 tarball | 同上一版 |

非本 repo 範圍備查:`~/.zcode/worktrees/6217`(jmcomic-downloader 殘留),未動。

## 7. I2C master IP(平行 session,2026-12-23/24;契約 = [tests/i2c/README.md](../tests/i2c/README.md))

一句話:spec → 兩個前端(手寫 RTL `sv` / XLS-DSLX combinational kernel + RTL 暫存器 shell `xls`)→ 同一套
TB(iverilog 139751 checks / Verilator 142286 / cocotb T1–T12,兩變體同數)→ `sv ≡ xls` 證明(sby k-induction)
→ 形式性質 P1–P8(兩個 kernel 各自證明)→ ORFS sky130hd GDS(Magic DRC 0 / netgen LVS match / WNS 0.00 @ 10 ns)。
QoR:sv 1276 std cells / 9218 µm²,xls 1213 / 8995 µm²(XLS kernel 小 2.4%)。

現況(03:10):`baseline-local-i2c2` **VERDICT GREEN**(ledger / log EXIT=0)— proven 28/0 → audit PASS →
verify **139 / 0 / 0**(新 9 閘已 capture 進 `tools/verify-gates.tsv`)→ regression **66 PASS / 0 FAIL / 2 SKIP**
(新 suite `e2e/i2c-sv-gds` 179 s 含 7 項簽核負控、`e2e/i2c-xls-gds` 159 s);baseline doc 已重生。
**linux 尚未跑**(docker volume 與 SDL5 session 共用,啟動前協調)。`tools/plan-tests.sh` SUITE_NEEDS 多了兩列,
其 selftest 的 z3 期望清單同步更新。

本 session 的檔(平行工作;另一 session 請勿動 / 勿 commit):`tests/i2c/`、`tests/orfs/i2c-sv|i2c-xls/`、`builder/orfs.sh`、
`tests/orfs/lvs_prep.py`、`tools/verify.sh`、`tools/regression.sh`、`tools/plan-tests.sh`、`tools/verify-gates.{sh,tsv}`、
`tools/eda-run.sh`、`docs/pitfalls.md`(I2C 節)、`docs/lessons.tsv`(L0073–L0081)、`docs/coverage.md`。

一定要知道的事(全部已有 tool 落點,見 pitfalls I2C 節 / lessons):
- 等價 / 性質閘的狀態比對必須錨定行首 —「NOT PROVEN (」含子字串「PROVEN (」(負控閘抓到的假綠)。
- yosys formal 不吃階層參考(`dut.state` 靜默變 undef → 證明空洞):wrapper 直接實例化 kernel 並自帶 state。
- `tools/eda-run.sh` 現在對任何在跑的 eda-* session 拒絕啟動(exit 3;並行須 `EDA_RUN_ALLOW_CONCURRENT=1`);
  改 `tools/` 之前(不只是啟動之前)先 `tools/eda-resume.sh` — 2026-12-24 01:36 曾讓另一 session 的
  `linux-cold-wt` 在 verify-volume 窗口 FAIL。
- `tools/verify-gates.sh capture/check` 對子 verify 帶 `VERIFY_GATES=0`(加閘後的雞生蛋)。
- XLS `--generator=pipeline` 對帶 I/O 的 proc 不可用(INTERNAL state_to_register_io_lowering;SDC 缺 GLOP)。
- `tests/orfs/lvs_prep.py` 多了選填 top 引數(預設 gcd,既有閘不變);ORFS 的 `6_finish.rpt` 在 `reports/`,不在 `results/`。

待辦:
- linux green:`tools/baseline.sh linux`(先與 SDL5 session 協調 volume / 冷建置量測,勿重疊)。
- P4 變體(FIFO / 10-bit / slave / stretch timeout / spike filter);更緊時脈的 sv-vs-xls QoR;I3C Basic sibling IP。
- commit:待 `baseline-local-i2c` 綠後,上列檔案可單獨 commit(lessons open = 0 已滿足)。

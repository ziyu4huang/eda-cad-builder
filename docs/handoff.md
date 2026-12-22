# 交接文件 — 2026-12-22 晚(自我改進迴圈 v2 開跑:SDL0 進料帳本落地)

> 給下一位接手的人 / agent(任何 harness 皆可)。先讀這份,再讀 [AGENTS.md](../AGENTS.md)、
> skill `.agents/skills/eda-long-run-protocol/`、計畫 [self-improve-plan-v2.md](self-improve-plan-v2.md)。
> 文件與程式碼衝突時以程式碼與 `git log` 為準。本檔每次交接整份覆寫(不累積歷史版)。

## 0. 執行中工作

**無。** 本檔寫入時 `tools/eda-resume.sh` = idle。接手第一件事仍是跑 `tools/eda-resume.sh`。
(_builds/audit-sdl0*.log 沒有 EXIT 行 — 它們是 plain 重定向的 audit,已完成且綠;之後 audit 一律走 `eda-run.sh`。)

本輪 run 紀錄(ledger 全有):

| what | 結果 |
|---|---|
| `verify-sdl0`(全量 `tools/verify.sh`,SDL0 樹)| **130 pass / 0 fail / 0 skip**、EXIT=0 |
| audit ×3(plain,非 eda-run)| commit 樹 EXIT=0(34 PASS);SDL0 樹 EXIT=0(35 PASS);**負控**(加 1 列 `open`)EXIT=1(`E14` → `FAIL: 教訓帳本契約`)|

## 1. 一句話現況

自我改進迴圈 v2 計畫寫完並經使用者裁決(D1–D8 全數照建議);**D6 先把 332 檔未 commit 工作拆 4 筆入 git**;
**SDL0 落地**:`docs/lessons.tsv`(46 列)+ `tools/lesson-lint.sh`(E1–E14 + selftest 11/11)+
`tools/eda-retro.sh`(收尾進料)+ audit 新閘(負控實證 EXIT=1)。下一步 = **SDL1 proven 層**
(`tools/baseline.sh proven [--sample|--full]`)。

## 2. repo 層狀態

| 狀態 | 內容 |
|---|---|
| 已 commit(12-22)| `921497cf6` VerilogEval expect → POSIX ERE + lint E8(310 task.yaml)· `633a7f6ab` 長跑協定 + Linux 冷建修法 + skills · `2aca5232d` **orfs-tune in-flight WIP(unwired;可單筆 revert)** · `c7f039f9d` plan v2 · `14dce92f7` **SDL0 進料帳本**(`loop: SDL0`)|
| in-flight | 無(orfs-tune 已以 WIP commit 入 git;接線與否 = §7 #2)|

## 3. 驗證(2026-12-22)

| 項目 | 狀態 |
|---|---|
| darwin `tools/verify.sh` **130 / 0 / 0** | ✅ `_builds/verify-sdl0-20261222-213731.log`(EXIT=0)|
| darwin `tools/audit-offline.sh` | ✅ EXIT=0,**35 PASS**(新閘「教訓帳本契約」;`_builds/audit-sdl0.log`)|
| 教訓帳本閘負控 | ✅ 加 1 列 `open` → E14 → audit EXIT=1(`_builds/audit-sdl0-negctl.log`)|
| `lesson-lint --selftest` | ✅ 12 / 12(正控 1 + 負控 11,含 E15 帳本縮水)|
| 啟動器 SIGPIPE 負控 | ✅ `tools/eda-run.sh x true \| head -0`:修前 rc=141 → 修後 rc=0(ledger START/FINISH 齊;拒絕路徑 rc=2 不變)|
| `eda-retro.sh` 正控 | ✅ 現行 handoff 復盤表 16 / 16 列;class 猜中 15 / 16 |
| regression | 本輪未跑(未動工具鏈 / 建置路徑;上輪 66/0/0 沿用)|
| **Linux audit(新閘在 mawk + bash 5 下的可攜性)** | ✅ `linux-audit-sdl0`(PHASES=audit 經 `baseline.sh linux`;verify-volume OK、**32 PASS、VERDICT GREEN、EXIT=0**;lesson-lint selftest 12/12)|
| E15 帳本縮水負控(commit 後) | ✅ 工作樹帳本截成 36 列 vs HEAD 48 → `E15` → audit EXIT=1(`_builds/audit-e15-negctl-*.log`);還原後 git 0 變更 |

## 4. 這一輪的復盤(已進帳本 `docs/lessons.tsv`;收尾改用 `tools/eda-retro.sh`)

| id | 症狀 | 根因 | 落點 |
|---|---|---|---|
| L0044 | awk 炸 `nonterminated character class`(regex literal 含 `#`)| BSD awk 把 regex literal 裡的 `#` 當註解 | tool:`tools/lesson-lint.sh`(regex 一律字串形;selftest 首跑即抓)+ pitfalls 測試/驗證節 |
| L0045→L0046 | bash 3.2 `set -u` 下 `"「$desc」"` 炸 unbound variable — **舊坑 #291 復發(+1)** | bash 3.2 把多位元組字元首 byte 併進變數名 | 原列 pitfall(#291)沒攔住 → 復發列升級為 tool(selftest 正控走過該行)|
| L0047 | `eda-run.sh … \| head -2`:啟動器 rc=141 被殺,但 tmux 已起、ledger 已寫 — 看起來像失敗 — **舊坑 #214 復發(+1)** | 啟動器的資訊行沒有對消費端早退做 SIGPIPE 自保 | tool:`eda-run.sh` tmux 啟動後 `trap '' PIPE` + 資訊行 `\|\| true`(負控見 §3)|
| L0048 | 一行未測的 `awk 'NR==FNR{next}'` 單檔案全略過 → 0 列檔 `mv` 蓋掉帳本;**且 0 列帳本 lint 綠、audit 也會綠** | 就地改寫沒有暫存 + 列數比對;lint 沒有「不得縮水」下限 | tool:`lesson-lint --min-rows`(E15;audit 以 HEAD 列數為下限);負控 min-rows 5 對 3 列 → E15 |
| — | 手拼 audit 用 plain 重定向 → 無 EXIT 行,`eda-resume` 列 NO-EXIT | 沒走 `eda-run.sh` | 規則 2;之後 audit 也走啟動器(本輪末筆 audit 已走)|

## 5. 一定要知道的事

- **收尾一律 `tools/eda-retro.sh`** → `--write` 進 `docs/lessons.tsv` → 分流到 `open` = 0 才 commit(audit 把關)。
  復發:同一 `root_cause` 逐字重用,E13 會擋「再用文字標 landed」。
- 開工第一步 `tools/eda-resume.sh`、啟動只用 `tools/eda-run.sh`;驗未 commit 工作 `LINUX_SRC_REF=WORKTREE`。
- macOS 的 tar 驗證不可信(bsdtar 隱藏 `._*`);一律消費端驗。
- 正在執行的 `baseline.sh` / `test-linux-docker.sh` 不編輯;docs / skills 可改。
- DSH 設定檔備份:`~/.dsh/profiles/desktop/cordis.patch.yml.bak-before-profile-20261221-194907`。
- 容器內 `ab.py` 帶 `LD_LIBRARY_PATH=/work/output/stage/lib`;Linux 全測 `BUILD_NPROC=9`。
- 新 clone 後 `git submodule update --init vendor/external/{klayout,sky130,cvdp-heavy}`。
- OpenViking(127.0.0.1:1933)不可達;歷史以 repo 文件為主,迴圈不依賴它。

## 6. 待辦與待決策

| # | 項目 | 說明 | 狀態 |
|---|---|---|---|
| 1 | **SDL1 proven 層** | `tools/baseline.sh proven [--sample N|--full]`:接線既有 selftest / 正控 / 負控,不新寫閘;負控 = good→starter 必紅;兩平台 | **下一步** |
| 2 | Linux audit 可攜性 | ✅ 2026-12-22 `linux-audit-sdl0` GREEN(見 §3)| 完成 |
| 3 | orfs-tune 原型接線 | 閾值 / 正負控 / verify 時間待裁決(WIP commit `2aca5232d`) | 待裁決 |
| 4 | SDL2 閘登錄表 → `SMOKE=` 子集 → coverage.md → skill-lint | 見 plan v2 §4 | 排隊 |
| 5 | 舊待辦沿用 | runner sc 範本修法、feedback 判定時機語義、toolloop-5、ADB/RTLLM、`output/` 舊 tarball | 同上一版 |

非本 repo 範圍備查:`~/.zcode/worktrees/6217`(jmcomic-downloader 殘留),未動。

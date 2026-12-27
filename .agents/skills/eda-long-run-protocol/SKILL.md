---
name: eda-long-run-protocol
description: 長跑(冷建置 / Linux 全測 / baseline)與 session resume 的硬協定 — 啟動前查現況、正規啟動器(tmux + 單一 log + EXIT 標記 + ledger)、工作樹快照與 volume 同步(含 submodule mirror、AppleDouble 消費端驗證)、shell 引號衛生、session 收尾復盤。觸發時機:任何 >10 分鐘的執行、session resume / 接手別人的 session、同步樹進 docker volume、要為未 commit 的工作做快照、長跑失敗後要續跑、session 結束寫 handoff 前。
---

# eda-long-run-protocol — 長跑與 resume 的硬協定

與其他 skill 的分工:`eda-baseline` 管判準、`eda-linux-docker` 管容器;**這支管「過程不失控」**。
每條規則都對應一次真實事故(日期),而且都有可執行閘 — 文字提醒會漏,閘不會。

## 鐵則(違反 = 事故重演)

1. **resume / 開工的第一步永遠是 `tools/eda-resume.sh`**(唯讀)。exit 3 = 有 `eda-*` 在跑:
   不得再啟動、不得動 volume、不得編輯任何正在執行的腳本。exit 0 才可以啟動。
   *(2026-12-21:冷建置 22:40 EXIT=1 放 21 小時沒人發現;隔天 resume 沒讀 log,差點在同一
   volume 重開 — 鐵則 4 的教訓)*
2. **啟動只用 `tools/eda-run.sh <what> <cmd...>`**。它保證:session `eda-<what>` 已存在則拒絕、
   每次新 log 檔、`EXIT=<rc>` 標記、`_builds/ledger.tsv` START/FINISH 各一行。
   不手拼 tmux 字串。*(2026-12-20:兩個 `$(date)` 分別展開 → log 與 EXIT 行可能落進不同檔;)
   *(繞過 `baseline.sh linux` 直接驅動 → BUILD_NPROC 與 doc 搬回都丟了)*
3. **狀態活在檔案,不活在對話 context**:ledger + log 尾 EXIT 行 + `docs/handoff.md` 的
   「執行中工作」段。context 一壓縮,「已啟動」這件事就會消失。啟動後立刻把 session / log /
   樹 sha 寫進 handoff 的執行中段;結束後改成結果。
4. **要驗未 commit 的工作 → `LINUX_SRC_REF=WORKTREE tools/baseline.sh linux`**。預設 `HEAD`
   會把 volume 內的 in-flight 檔案悄悄覆蓋回 commit 版 — 全綠但測錯樹。快照走暫存 index
   (`tools/tree-snapshot.sh tree`),**絕不為了快照開分支 commit 使用者的工作**。
   *(2026-12-20:把未 commit 的 orfs-tune 工作 commit 到 `cold-snapshot-tmp` 再還原 — 兩次動 git 狀態)*
5. **同步進 volume 後必跑消費端驗證 `tools/tree-snapshot.sh verify-volume <vol> <image>`**:
   0 AppleDouble、submodule mirror 非空、in-flight 檔雜湊與主機一致。fail-closed。
6. **macOS 上任何 tar → `COPYFILE_DISABLE=1 tar --no-xattrs`**,而且**不要用 macOS 的 `tar -tf`
   驗證** — bsdtar 會把 xattr 合成 `._*` 卻不在自家列表顯示(假綠燈:macOS 看 0、GNU tar 看 73)。
   驗證一律在消費端(容器內 GNU tar / find)。*(2026-12-20:252,166 個 `._*` 污染;修了主樹卻
   沒遷移到 external mirror 的 tar 步驟 → 又 74 個)*
7. **`git archive` 不帶 submodule 內容**(只有 gitlink)。全新 volume 要 `seed-volume`;少了
   mirror,消費組件 die 或被 SKIP 而不報錯。*(2026-12-20 實證:volume 內 `vendor/external/*` 全空)*
8. **多行 / 巢狀 shell 不寫在工具呼叫的字串裡**:寫成腳本檔再執行(本 repo 的 `tools/*.sh`),
   或 `printf %q` 成 `.cmd` 檔。*(2026-12-20:巢狀 bash -c 引號,兩次 `syntax error: unexpected end of file`)*
   容器內的 ad-hoc 指令一律 `tools/container-sh.sh <script.sh>`(腳本經 stdin 交給容器;`--selftest` 正控 1 + 負控 3)。
   *(2026-12-20:巢狀 bash -c 引號,兩次 `syntax error: unexpected end of file`;**2026-12-27 同根因第三次復發**:
   `docker run … bash -c "…awk '…'…"` 三次爆破、一次回傳 0 列假結果 — L0100)*
9. **探索性輸出一律限流**(`| head -n N`、`grep -c`):一個沒限流的 `diff` 能把 150 行灌進 context,
   加速下一次壓縮。*(2026-12-21 自踩)*
10. **正在執行的腳本不編輯**:`baseline.sh`、`test-linux-docker.sh` 在 host 端跑時,bash 分塊讀檔;
    container 端跑的是 volume 內副本,host 的 docs / skills / .agents 可以改,`tools/` 要等 EXIT。
    *(鐵則 5 延伸)*
11. **regression 與 doc 搬回必須同一輪 invocation**。每輪 `baseline.sh linux` 開頭的 `git archive`
    同步會把容器內 regression 剛生成的 doc 覆蓋回 commit 版;`PHASES` 分段只是除錯手段,
    收尾一律整輪。*(2026-12-21:分段跑後搬回的是 12-19 的舊 doc,看起來全綠)*
12. **啟動後、verify-volume 完成前不要改工作樹**:閘比對的是「此刻主機檔 vs volume」,
    期間改檔會被判不一致而中止(2026-12-21 自踩:啟動後加了一行 pitfalls)。

## 標準動線

```bash
tools/eda-resume.sh                                   # 1 唯讀;exit 3 → 停,追蹤即可
tools/tree-snapshot.sh seed-volume eda-linux-u22gcc13 ubuntu:22.04   # 2 同步 + 補 mirror(可省,baseline 會做)
tools/tree-snapshot.sh verify-volume eda-linux-u22gcc13 ubuntu:22.04 # 3 消費端驗證
tools/eda-run.sh linux-cold env BUILD_NPROC=9 LINUX_SRC_REF=WORKTREE tools/baseline.sh linux
                                                       # 4 正規啟動(冷建置)
tools/eda-run.sh linux-resume env BUILD_START=<comp> BUILD_NPROC=9 LINUX_SRC_REF=WORKTREE tools/baseline.sh linux
                                                       # 4b 續建(中斷 / 修 builder 後)
eda_runs_status / tail -n 5 _builds/<what>-<ts>.log    # 5 追蹤;EXIT= 行 = 完成
```

- 續建的 `BUILD_START` = log 裡**失敗 / 最後完成組件的下一個(含要重跑者)**;該組件之前若已在本輪
  冷建,續跑不損「從零建置」證據 — 再冷跑一次只增加時間,不增加證據。
- 判準全測不開 `USE_CCACHE`;迭代入場才開。
- `what` 命名:`linux-cold`(冷建)、`linux-resume`(續建)、`baseline-local`。

## 收尾(每個 session 結束前 5 分鐘)

1. `tools/eda-resume.sh` 確認 idle(或把在跑的 session / log 寫進 handoff 的「執行中工作」)
2. 復盤走 `tools/eda-retro.sh`(盤點自帳本最新一日的 commit / ledger 失敗 / handoff 復盤表 → 草稿),
   `--write` 進 `docs/lessons.tsv` 後分流:每個失誤一行 — 症狀 → 根因 → **落點**(tool / skill /
   pitfall / debt)。沒有落點的教訓 = 下次會再踩;同一根因復發若要標 landed,landing 必須是 tool
   (lint E13)。pitfall 條目要標 **verified-on**(darwin / linux)。**`open` 列 = 0 才 commit**
   (audit 以 `tools/lesson-lint.sh --max-open 0` 把關;2026-12-22 SDL0 落地)。
3. `docs/handoff.md` 整份覆寫:現況、repo 層狀態、一定要知道的事、待辦與待決策。

## 失誤分類(用來決定教訓落在哪)

| 類 | 症狀 | 落點 |
|---|---|---|
| K 知識 | 已知坑再踩、單平台假設(路徑、佈局) | builder 修法 + pitfall(附閘名 + verified-on)|
| P 協定 | 狀態遺失、重複啟動、繞過正規入口 | `tools/eda-run.sh` / `eda-resume.sh` + 本 skill |
| T 工具保真 | 引號炸、JSON 工具呼叫格式錯 | 規則 8(腳本檔 / `.cmd` 檔)|
| D 紀律 | 輸出未限流、沒驗證就宣稱 | 規則 9、消費端驗證 |

模型 / DSH 設定檔見同目錄 [agent-profile.md](agent-profile.md)(可重現,不手調)。

相關:`eda-baseline`(判準與 doc 搬回)、`eda-linux-docker`(映像 / volume / ccache)、
`docs/pitfalls.md`(症狀索引)、`docs/handoff.md`(最新交接)。

---
name: eda-dispatch
description: 用子代理平行做可獨立的工作(benchmark 收錄、patch 物化、文件微調)的標準動線 — 佇列與隔離工作樹(tools/dispatch.ts)、任務書必含條款、整合前閘、主 session 收案重驗、子代理被中斷時的接手;附歷次踩坑(症狀 → 根因 → 做法)。觸發時機:要把一批工作項拆給多個子代理、要寫任務書、子代理回報後要整合、子代理失聯或被用量上限打斷。
---

# eda-dispatch — 子代理平行派工的標準動線

**心智模型:子代理 = 在隔離工作樹裡的「提案者」,主 session = 唯一的「整合者」。
子代理的回報是線索不是結論;沒有被主 session 用正式路徑重驗過的東西不算完成。**

## 一、什麼可以派、派給誰

| 工作性質 | 做法 | 為什麼 |
|---|---|---|
| 單純執行(收一個 benchmark、照食譜物化一個 patch、改文件)| flash 子代理 | 便宜、夠用 |
| 微調 / 判斷題(轉錄器語義、verifier 判定層)| 強模型子代理 | 要讀懂上游程式 |
| **會動共用程式**(`ab.py`、`verify.sh`、`audit-offline.sh`、`dispatch.ts` 本身)| 不派 — 主 session 自己做,或單獨一項隔離跑 | 多個工作樹同時改同一個共用檔,整合時互相蓋掉 |
| 長跑(> 10 分鐘的全量驗證)| 掛 tmux,不放在子代理的 session 裡 | session 重啟會殺掉背景 job |

- **並發預設 2**:重點是**同時連線數**,不是換模型 — 4 個併發會撞 provider 限流。
- 子代理只能由主 session 派;子代理不得再派子代理。
- 已驗過的不重驗(收集期的驗證深度見 `eda-bench-collect` 與使用者指示)。

## 二、佇列與工作樹(`tools/dispatch.ts`,Bun)

```
ITEMS[]        工作項表:id / title / allow(准許寫入的路徑前綴)
_builds/wt/<id>     每項一個 git worktree(detached HEAD,gitignored)
                    output/ _libs/ _toolchain/ → symlink 到主樹的暖建置(共用、唯讀用)
_builds/dispatch/   state.json、<id>-<閘名>.log、子代理報告
```

```bash
bun tools/dispatch.ts init | status                 # 建佇列 / 總覽
bun tools/dispatch.ts brief <id>                    # 工作樹路徑 + allow 前綴 → 貼進任務書
bun tools/dispatch.ts start <id>                    # 開工作樹(pending / retry 才可)
bun tools/dispatch.ts finish <id> [--fail]          # 收案:越界檢查 + 列變更
bun tools/dispatch.ts integrate <id>                # 整合前閘 → 複製回主樹
bun tools/dispatch.ts reopen <id>                   # 只改狀態(收案誤判後重跑 finish)
bun tools/dispatch.ts drop <id>                     # 移除工作樹
bun tools/dispatch.ts watch                         # 執行中項目:耗時 / tmux / 報告尾
bun tools/dispatch.ts selftest                      # 整合前閘的對照測試(動閘後必跑)
```

`allow` 用前綴表,**愈窄愈好**:`tools/make_<n>_taskpack.sh`、`tools/agentbench/taskpack/<n>/`、
`tools/agentbench/<n>_`、`vendor/src/<n>-fixture/`。新工作項 = `ITEMS` 加一行。

## 三、任務書必含條款(缺一條就會出事)

| 條款 | 寫法 | 對應的踩過的坑 |
|---|---|---|
| 工作範圍 | 工作樹絕對路徑 + **只准寫入**的前綴清單(`brief <id>` 的輸出)| 子代理改到主樹 / 別項的檔 |
| 共用唯讀 | `output/ _libs/ _toolchain/` 是主樹的 symlink:**唯讀**;不得 `rm -rf` 任何共用目錄下的東西(含 `__pycache__`)| 子代理刪了共用 cocotb 的快取目錄 |
| git | **唯讀**:`git status / diff / log` 可,`add / commit / push / stash / checkout -- <別人的檔>` 不可 | 歷史被弄亂、越界變更被藏起來 |
| 環境 | 一律 `bash -c 'set -e; source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH"; …'`;python 用 stage 的 | zsh source common.sh 會炸 |
| 輸出寫檔 | 判定成敗一律「輸出寫檔 → 對檔案 grep / 看 rc」;禁 `cmd \| tail`、禁 `var="$(cmd \| head)"` | pipe 蓋掉 rc,壞檢查被 push 上去 |
| 落盤 | **先落盤再完美**:做到一個階段就寫檔,不要全部想完再一次輸出;單次寫檔 ≤ 150 行 | 長回應觸發長度上限、被硬停後一無所有 |
| 不確定就停 | 授權條款、金鑰、需要動共用程式的情況 → **停下列出問題**,不要自行裁決 | razavi 授權、動到官方驗證環境 |
| 報告 | 寫在工作樹內的指定路徑:做了什麼 / 沒做什麼 / 自檢指令與原始輸出 / 待主 session 補的事(例:verifier 殼)| 口頭「全綠」無法重現 |

範本:`.agents/skills/eda-dispatch/brief-template.md`。

## 四、收案:主 session 的整合清單(逐項做,不可跳)

```
watch → finish(越界檢查)→ integrate(整合前閘)→ 補殼 / 註冊 → 正式路徑重驗 → 抽樣閘 → 文件 → audit → commit
```

1. **`finish`**:越界 = 退回。共用 symlink 不算越界;主 session 自己放進工作樹的除錯檔要自己清。 (*§六「越界檢查把共用 symlink 判成越界」;閘:`tools/dispatch.ts finish`*)
2. **`integrate` 的整合前閘**(任一不過 = 不複製任何檔):
   - 改到 `tools/agentbench/taskpack/<bench>` → `tools/taskpack-lint.sh`(**整合前模式**:
     verifier 殼不存在只列 TODO,不算錯 — 子代理不得寫 `verifiers/`,殼由主 session 裝);
   - 改到 `patches/<系列>` → `tools/patch-replay.sh <系列>`(可在基準樹重放 + 標頭無絕對路徑)。
   子代理**自檢全綠、pack 卻跑不了**的實證形態:缺 `top` 欄、純數字題名沒加引號、
   殼不存在、腳本沒執行權限、產物含本機絕對路徑。
3. **補主樹才有的東西**:安裝 verifier 殼、`tools/build.sh` 的 unit 註冊、`verify.sh` 抽樣閘
   (good → PASS、starter → FAIL)。
4. **正式路徑重驗**(在主樹,不是看子代理的報告):`tools/agentbench/ab.py` 對**全數題**跑 —
   `--check` byte-identical、正控 PASS、stub/空交付 FAIL。子代理回報不可當結論:三個案子
   (缺 top 欄、數字題名、無執行權限)都是回報「自檢通過」後在主樹才現形。
   驗證深度按階段:收集期 = 初步(能 compile、跑得通);**verifier / 判定層一改,先前的自檢結果作廢**。
5. **無正控要寫明**:上游不釋出參考解時只有負控,文件、README、lint 的無正控計數都要載明。
6. **不收也要留痕**:拒收理由寫進判定表與 todo;完整報告留本機 `_builds/dispatch-reports/`, (*AGENTS 動線 F;拒收表 = `docs/todo.md` 與 `docs/agent-ic-baseline.md` §4a*)
   不進 git。
7. **文件同步**:`tools/agentbench/README.md`、`docs/agent-benchmarks.md`、`docs/agent-ic-baseline.md` §4a、
   `docs/todo.md`;verify 項數有變 → AGENTS.md 與 README.md 的「N 項」。
8. **`tools/audit-offline.sh` 綠 → `git status` 確認 → commit / push**(主 session)。
   `.zcode/`、`results.xml`、run dir 不進 commit。
9. **`drop`** 工作樹。 (*`tools/dispatch.ts drop`;工作樹在 `_builds/wt/<id>`(gitignored)*)

## 五、子代理被中斷時的接手

症狀:子代理停住不報、`watch` 看到耗時異常、或 provider 回用量上限錯誤。

1. **stall ≠ 死亡**:先 `watch` 看工作樹裡有沒有新檔在長、tmux 有沒有在跑;不要急著殺。 (*2026-12-16 探針 §5:stall ≠ 死亡 — `docs/agentbench-glm54-probe.md`*)
2. 真的被限流 / 用量上限打斷 → **主 session 接手**,不要原地重派(同一個 provider 帳號, (*2026-12-17 provider 5 小時用量上限實證;§六「子代理做到一半消失」*)
   重派一樣會撞)。接手步驟:讀工作樹裡已落盤的報告與變更(`finish` 列出)→ 判定完成度 →
   從斷點續做。
3. **不要重跑會清場的前置腳本**(會 `rm -rf` 舊證據);看門腳本在硬停收案後要把該題從時刻表移掉。 (*不要重跑會清場的前置腳本 — §五 3;`tools/dispatch.ts watch`*)
4. 別的 harness 收不到本 session 子代理的通知、也停不了它們 — 跨 harness 交接時要寫明。 (*跨 harness 交接寫明 — 2026-12-16 ZCode → DSH 路線切換實證,`docs/agentbench-glm54-probe.md` §12*)
5. 接手後一樣走第四節清單;「沒有子代理報告」要在 commit 訊息或文件寫明。 (*§四清單;閘:`tools/taskpack-lint.sh` 整合前模式 + `tools/patch-replay.sh`*)

## 六、歷次踩坑(症狀 → 根因 → 做法)

| 症狀 | 根因 | 做法 |
|---|---|---|
| 壞掉的 patch 標頭檢查被 push(`--- /dev/null` 也被判成絕對路徑)| `tools/patch-replay.sh \| tail` — pipe 吃掉 rc,看到的只是 tail 的 0 | 判定一律「寫檔 → 看 rc」;`/dev/null` 新增/刪除檔標頭要豁免 |
| audit 在隔離工作樹報 external mirror pin 紅字 | 未初始化的 submodule 目錄是空的,`git -C <空目錄> rev-parse` 往上走到 worktree 的 HEAD,跟 pin 比對失敗 | pin 檢查前先比對 `rev-parse --show-toplevel` 與預期路徑,不同 → SKIP |
| audit 新閘「永遠綠」 | 寫成 `cmd > f \|\| true; rc=$?` — rc 拿到的是 `true` | `set +e; cmd; rc=$?; set -e`;**新閘一定要有負控**(放一個壞例進去,必須紅)|
| 負控「通過」但其實沒測到 | 壞例沒真的建出來(`mkdir -p` 少一層、測試環境沒 stage python → SKIP rc 0)| 負控前先 `ls` 確認壞例在;SKIP 不算通過 |
| 越界檢查把共用 symlink 判成越界 | `output/ _libs/ _toolchain/` 本來就是工作樹裡的連結 | scope 檢查排除 SHARED_LINKS |
| 整合後主樹 `ab.py` 直接 Traceback | 子代理在自己的簡化腳本上自檢,沒走正式路徑 | 整合前 lint + 主 session 走 `ab.py` 全數重驗 |
| 子代理做到一半消失 | provider 5 小時用量上限 | 主 session 接手;併發 ≤ 2 |
| 動了共用 stage 目錄 | 子代理把某個函式庫目錄整個刪掉重建 | `rm -rf` 共用目錄列為禁止;清理只刪明確的檔案 glob |
| 多個子代理同時回報,不知道信誰 | 回報格式不一、數字各說各話 | 報告必含「自檢指令 + 原始輸出」;數字以主 session 重跑為準 |

## 七、改動「檢查本身」的規矩

- 新增或修改任何閘(lint、patch-replay、audit 段、verify gate):
  1. 先對全量跑一次看**誤報**(首版 lint 把 137 個跑過 cocotb 的題目判成錯誤);
  2. 做**負控**(壞例必紅)與**正控**(好例必綠),SKIP 不算過; (*新閘必附負控 — AGENTS 動線 G;閘:`tools/dispatch.ts selftest`*)
  3. 會重複發生的就做成自我測試:`bun tools/dispatch.ts selftest`(開拋棄式工作樹、放壞題、
     確認被擋、清場)——**沒被實際觸發過的檢查不可信**;
  4. 閘的輸出寫檔,用 rc 判定。
- 檢查規則要分清「我們的產物」與「別人的資料」:上游 README 裡別人的 `/home/<作者>/` 路徑
  不是我們外洩帳號,只計數;本機使用者的絕對路徑才是錯誤。磁碟上未追蹤的 `__pycache__` 是
  執行期殘留,只計數;「追蹤了可重建檔」由 audit 的 tracked 檔閘把關。

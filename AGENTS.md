# AGENTS.md — agent 工作指南

給在本 repo 工作的 agent(與新人)的操作手冊:環境怎麼設、常見任務的動線、
哪些行為會弄壞東西。**動工前先掃 [docs/pitfalls.md](docs/pitfalls.md) 的症狀索引** —
大多數坑已經踩過並記錄在案。

## 這是什麼 repo

離線自含的開源 EDA 工具鏈(yosys/nextpnr/OpenSTA/OpenROAD/ngspice/sby/cocotb/fusesoc/…),
全部依賴 vendor 進 repo、離線可重建,並以 **SERV RV32E 真設計基線**(`tests/serv/`)
驗證全鏈。範圍與判準見 [docs/MVP.md](docs/MVP.md)。

## 鐵則(違反 = 弄壞東西)

1. **離線契約**:`build.sh` / `verify.sh` / `regression.sh` / `pack.sh` / `audit-offline.sh`
   一律不得觸網。只有 `tools/vendor.sh` 與 `tools/make_asap7_pnr_fixture.sh` 在「有網路的
   機器」跑,產物(來源樹/trimmed fixture)commit 進 repo,離線端不再抓任何東西。
2. **stage 樹是所有組件共用的**(`output/stage`):清理時只刪明確的檔案 glob
   (如 `libyices*.a`),**絕不 `rm -rf` 共用目錄** — 曾把 python stdlib 連帶刪掉。
3. **fixture 進 `tests/` 並 commit、離線可跑**;需要網路的前置寫成 `tools/` 產生器
   (慣例見 `tools/make_asap7_pnr_fixture.sh`:網路機抓來源 → trim → 成品 commit,
   來源快取放 `vendor/src/<name>-fixture/`)。
4. **兩平台 green 才算 green**:darwin arm64(native)+ linux arm64(docker 斷網,
   映像版本見 `tools/test-linux-docker.sh`)。Linux 驗證工作樹用獨立副本/容器
   (避免 Linux ELF 汙染 macOS 的 `_toolchain`),長跑前先 rsync 同步最新 `tests/`、`tools/`。
5. **`common.sh` 開 `pipefail`**:`cmd | grep -q` 的早退會讓 cmd 吃 SIGPIPE(141)
   蓋掉判定 → 產物寫檔,再對檔案 grep(verify.sh 全部遵守此模式,照抄即可)。
6. 動 git 前 `git status` 確認;`.zcode/`、`results.xml`(cocotb 暫存)不進 commit。
   **`.agents/skills/` = 專案 agent 技能,通用 harness 慣例(與 `~/.agents/skills/`
   同構),要 commit**(2026-12-14 自 `.zcode/skills/` 移入,各 harness 皆可讀)。

## 環境(每個 shell 都要)

一律用 **bash**(common.sh 用到 BASH_SOURCE;zsh 直接 source 會炸):

```bash
bash -c 'set -e; source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH";
         <你的命令>'                    # 建置/驗證工具全在 $STAGE_ROOT/bin
```

- `builder/common.sh` 提供 `REPO_ROOT / STAGE_ROOT / BUILDS_ROOT / LIBS_ROOT / NPROC`。
- `common.sh` 本身是 `set -euo pipefail`(**含 -e**):要「記錄失敗後繼續」的腳本(如 `tools/proven.sh`)
  source 之後自行 `set +e`,否則第一個非 0 的受測指令就把腳本殺了(2026-12-22 實證)。
- Python(amaranth/migen/cocotb/fusesoc/sby…)= `output/stage/bin/python3`,不要用系統 python。
- cocotb 跑法(iverilog VPI)與所需 env(`PYTHONHOME/LIBPYTHON_LOC/COCOTB_RESOLVE_X`)
  照抄 `tools/verify.sh` 的 cocotb 段。

## 常用命令

```bash
tools/build.sh                     # 全量離線建置 → output/stage
# START=<comp> / ONLY=<comp>       # 續建 / 單組件(極快迭代:python ~5min)
# GROUP=<g1,g2> / STAGE=<stage>    # 選擇性建置(群組閉包 / 階段前綴;單一真相表 =
#                                  # builder/components.tsv;與 ONLY/START 互斥)
# tools/build.sh --list / --check / --list-sources   # 乾跑 / 校驗 / 來源食譜
# tools/build.sh --force              # 忽略「已建即跳過」marker 全部重編(FORCE=<csv> 指定組件)
# tools/build.sh --bless              # 為已建 stage 補指紋 marker(暖採用;前提 stage 確由目前來源建出)
#                                   # marker = stage/share/eda/components.d/<name>:builder 腳本 + common.sh + tsv 列
#                                   # + 來源 MANIFEST pin + patches + deps marker 皆未變 → 暖重跑秒級(2026-12-23:5s / 60 skip)
#                                   # marker 不全或 FORCE=1 的全量跑 = 冷建:非 eda-run.sh / ALLOW_COLD=1 / 容器 PHASES 一律拒(L0063)
tools/cold-build.sh               # 冷建置量測:只清組件建置目錄 + _libs + stage(不清 _builds 的 ledger / log)→ 印 COLD_WALL_SECS
tools/skip-marker-selftest.sh    # 「已建即跳過」marker 的正控 / 負控 / 守衛對照(10 項,~15s;每個控制先斷言壞例存在)
tools/verify.sh                    # 煙囪驗證(全綠 = 建置可信;閘數 = tools/verify-gates.sh count,現 141)
tools/xls2gds.sh                   # MVP:XLS DSLX spec → GDS 全鏈(mac16)
tools/regression.sh                # 上游回歸 → docs/regression-baseline-<os>-<arch>.md(自動重產)
                                   # SUITES='<glob>' 可選擇性執行(前置鏈自動帶入;未選記 NOTRUN;
                                   # 過濾模式不寫 baseline doc — 全量才構成基準)
tools/audit-offline.sh             # 離線性稽核(零網路 + vendor 完整 + 無可重建檔追蹤)
tools/baseline.sh                  # 統一 baseline 入口:local=三件套+doc 重生+逐 suite diff;
                                   # linux=docker 斷網全測+doc 搬回(標準環境 = ubuntu 22.04
                                   # + gcc-13,對齊公司落地機;映像 oss-eda-ubuntu-prereq-
                                   # u22gcc13:1、樹 volume eda-linux-u22gcc13 暖用不冷跑;
                                   # REBUILD_IMAGE=1 映像從頭重建;LINUX_TARGET=u24 退回
                                   # 24.04 舊基準;BASELINE_LINUX_TREE=bind 退路;
                                   # USE_CCACHE=1 迭代加速、判準全測勿開);report=baseline
                                   # 新鮮度(動線見 .agents/skills/eda-baseline/)
tools/baseline.sh linux-audit     # 容器 audit 煙囪(≈ 5 分):同步 → verify-volume → 容器內 audit-only;不 build/verify/regression;
                                   # 新增或改 audit 檢查 / 產生器後、commit 前必跑(host 綠 ≠ 容器綠,L0099)
tools/baseline.sh proven           # L1 儀器層:全部 selftest + 每 pack 正控/負控抽樣(~2 分);
                                   # local 先跑它,紅則 exit 4 不跑三件套;--full / --selftest
tools/verify-gates.sh count|list|static|check|capture   # verify 閘登錄表(tools/verify-gates.tsv):
                                   # count = 閘數單一真相;list --comps/--area = SMOKE= 子集源;
                                   # static(audit)= 每個 ok/run 呼叫點都在表;check = 跑 verify 動態比對;
                                   # capture = 改了閘就重捕(verify 尾端斷言會擋未重捕)
                                   # platform-rows = 本平台在每個平台條件閘站點都有變體列(audit;L0098)
tools/ihp-integrity.sh [--selftest] # external pdk-ihp 完整性(**integrity only**;本 repo 尚無 IHP 消費者):pdk.sha256 11/11 +
                                   # expected.json files + 清單 11 列;--selftest 正控 1 + 負控 5(verify 兩閘呼叫)
tools/container-sh.sh <script.sh> # 在標準離線容器內執行腳本檔(stdin;--network none)— ad-hoc 容器指令的唯一寫法,
                                   # 不要在工具呼叫裡手寫 docker run … bash -c "…"(巢狀引號必炸,L0100)
tools/coverage-gen.sh [--check]    # docs/coverage.md 覆蓋矩陣(段 × 閘 × suite × 題 × skill;audit 把關過期)
tools/skill-lint.sh [--selftest]   # .agents/skills 契約:觸發時機 / 路徑存在 / 每條規則引證據(audit)
tools/ci-contract.sh             # CI 版離線契約(不 build、不 init submodule):license/submodule-lint selftest+lint、
                                   # verify-gates static+platform-rows、skill-lint、audit;=.github/workflows/offline-contract.yml 呼叫
tools/license-lint.sh [--selftest] # 授權契約:每個 MANIFEST 來源在 vendor/LICENSES.tsv 恰一列(人工確認)、
                                   # evidence 檔存在、repo 根 LICENSE = Apache-2.0(audit;新增 vendored 組件必補列)
tools/submodule-lint.sh [--selftest] # external submodule 契約:.gitmodules 相對 URL、命名/路徑、index gitlink ==
                                   # vendor/EXTERNAL.txt commit、反向不漏列(audit;對齊 rust A6)
tools/agentbench/ab.py check [--strict]  # AB5 私有題污染閘:預設只收「內容詞」(hidden module ≠ 檔名 stem、不在公開面、<3 pack);
                                   # 結構詞 / 慣用名(檔名 stem、testbench 類)不誤報;--strict = 舊行為全收;feedback 遮蔽仍用全集
tools/vendor.sh                    # (網路機)抓來源 + 更新 MANIFEST;skip-existing,重跑安全
tools/pack.sh                      # 打包搬遷 tarball
tools/test-linux-docker.sh         # Linux 斷網驗證(階段一備映像 → 階段二 network none);
                                   # WORKDIR=volume:<name> 掛 volume、PHASES/BUILD_ONLY 可
                                   # 只跑建置段、USE_CCACHE=1 開 ccache 衍生映像
```

**長跑(>10 分:baseline、Linux 全測、全量建置)一律掛 tmux**,不要用 agent session 的
背景 job(session 重啟會殺掉它;2026-12-13 實證打斷 baseline):

```bash
tmux new-session -d -s eda-<what> "cd $(git rev-parse --show-toplevel) && \
  { <cmd> >> _builds/<what>.log 2>&1; echo \"EXIT=\$?\" >> _builds/<what>.log; }"
tmux ls; tail -20 _builds/<what>.log   # 查進度;log 尾的 EXIT 行 = 完成標記
```

tmux server 與 agent session 無關,重啟 ZCode 不影響;macOS 重開機才會殺(log 恆存,
重啟後以 log + EXIT 行判斷要不要重跑)。docker 長跑(baseline linux)同樣在 tmux 內跑。

**長跑 / resume 一律走 `.agents/skills/eda-long-run-protocol/`**:開工第一步 `tools/eda-resume.sh`
(exit 3 = 有工作在跑,不得重啟);啟動只用 `tools/eda-run.sh <what> <cmd...>`(tmux + 單一 log +
EXIT 標記 + `_builds/ledger.tsv`);要驗未 commit 的工作用 `LINUX_SRC_REF=WORKTREE`;同步進 volume
後 `tools/tree-snapshot.sh verify-volume` 必綠(0 AppleDouble、mirror 齊、in-flight 雜湊一致)。

**session 收尾一律 `tools/eda-retro.sh`**:盤點自帳本最新一日的 commit / ledger 失敗 / handoff 復盤表 →
草稿(`--write`)進 `docs/lessons.tsv`,分流完(`open` = 0)才 commit — audit 以 `tools/lesson-lint.sh
--max-open 0` 把關;同一根因復發若要標 landed,landing 必須是 tool(lint E13)。

**收尾進料走 `.agents/skills/eda-lesson-intake/`;寫 / 改任何 skill 走 `.agents/skills/eda-skill-authoring/`**
(front-matter 觸發契約、每條規則引證據、正控 + 負控;`tools/skill-lint.sh` + audit 把關)。領域 skill:`eda-rtl2gds`、`eda-sim-tb`。

**sparse/partial clone 樹**(見 [docs/repo-layout.md](docs/repo-layout.md) §3):
`baseline.sh local` 拒跑、audit 對未 checkout 來源記 SKIP;`git archive`/`git diff`
讀缺 blob 會觸網(lazy fetch)。Linux 斷網全測一律用全量 hydrate 樹。

## 常見任務動線

### A. 新增 vendored 組件
1. `tools/vendor.sh` 加 `fetch_git <name> <url> <ref>` / `fetch_tar <name> <url>`
   (pill:MANIFEST 逐行記 URL+SHA;超大 repo 比照 openroad/z3 做 slim:刪 test/doc)。
2. 寫 `builder/<name>.sh`(用 `prepare_src <name>` 取來源;CMake 依賴路徑一律指
   `$LIBS_ROOT`/`$STAGE_ROOT`,**絕不讓它解析到系統標頭** — macOS SDK 會蒙混、Linux 裸機炸)。
   對上游源碼的逐處修改進 `patches/<name>/NNNN-*.patch`(builder 以 glob 迴圈套用,
   慣例與 rebase 流程見 [patches/README.md](patches/README.md));機械全樹改寫才用
   builder 內確定性腳本段。
3. `tools/build.sh` 接線,離線機驗證;`verify.sh` 加 `<name> --version` 項。
4. 動工前先掃 `docs/pitfalls.md`(clang-21/pkgconf/cmake-4/boost/yosys LINKFLAGS/
   or-tools BZip2… 的既有修法都在 builder/*.sh 裡)。

### B. 新增 verify gate
1. fixture 放 `tests/<area>/`,**自含 + 離線**;一個 `ok`/`bad` = 計數一項。
2. P&R 類 gate(asap7):綜合尾端必帶
   `hilomap -singleton -hicell TIEHIx1_ASAP7_75t_R H -locell TIELOx1_ASAP7_75t_R L`
   — 常數 net 不映射成 tie cell 會被 detailed_route 拒絕(DRT-0305)。
3. cocotb fixture:所有 rtl 檔統一 `timescale`;跑的時候帶 `COCOTB_RESOLVE_X=ZEROS`。
4. 計數會變 — README/AGENTS 的「N 項」表述跟著更新。
   **改完跑 `tools/verify-gates.sh capture` 重捕登錄表**(~5 分):verify.sh 尾端斷言「閘數 ≠ 登錄表列數」
   會把未重捕的改動擋成紅燈;audit 的 `static` 另擋「加了 ok/run 呼叫點卻沒重捕」。
   **兩平台各捕一次,再 `tools/verify-gates.sh merge <另一平台的 tsv>`**:平台條件閘(`PLATFORM_SITES`)
   每平台一列;只捕 darwin 會讓 Linux verify 印「139 pass」卻 EXIT=1(閘數 ≠ 本平台列數,2026-12-24 / 12-27 兩次)。
   `count` = 本平台實際計數的列(不是全表列數)。
5. run dir / log 路徑一律顯式加 `/`(`"${rd:?}/log-….txt"`);新 gate 加完**兩平台各跑一次
   全量 verify**(單一指令層測試涵蓋不到 gate 的接管)。

### C. 新增 regression suite
`tools/regression.sh` 加 `suite "名稱" <dir> <cmd>`(log 名會做 `/` sanitize)+
文末說明段加一行;baseline 文件會自動重產,兩平台重跑對照。

### D. 更新真設計基線 / fixture
- SERV 相關全在 `tests/serv/`(快照含 2 個 fixture-only patch:iverilog 前向宣告、
  timescale — 更新快照時要重套,見檔內註記與 `tests/serv/README.md`)。
- asap7 fixture 改白名單 → 跑 `tools/make_asap7_pnr_fixture.sh` 重生 → commit 成品。

### E. 升級上游工具
- sby/eqy/mcy 要與 yosys **同一 tag**(pinned 同步升)。
- nextpnr main 搭 icestorm main(chipdb 欄位耦合,混版本會 KeyError)。
- 升級動線:`VENDOR_FORCE=1 tools/vendor.sh` 重抓 → `tools/patch-replay.sh <comp>` 驗
  patch 系列可重放(衝突比照 patches/README.md rebase 流程重做)→ 建置。
- 升級後:`verify.sh` 全綠 + `regression.sh` 兩平台重跑對照 baseline(FAIL 0 秒幾乎都是
  harness bug 不是工具 bug;SKIP 必須帶理由)。

### F. 收錄外部 agent benchmark / 改 taskpack 產生器
載入 skill `.agents/skills/eda-bench-collect/`:授權閘 → 來源快取 → 決定性轉錄器 → fail-closed
自檢 → 兩平台全量雙向自檢(官方解必 PASS、starter 必 FAIL)→ 拒收題留痕(動態拒收表)。
正控不過時照階梯做對照(轉錄 → 版本 → 平台 → 建置組態),不要照單一線索下結論;
**verifier / 判定層一改,先前的自檢結果作廢**。

### G. 把工作拆給多個子代理平行做
載入 skill `.agents/skills/eda-dispatch/`:佇列 + 隔離工作樹(`tools/dispatch.ts`,並發預設 2、
單純工作派 flash)→ 任務書必含條款(範本 `brief-template.md`)→ 整合前閘(`tools/taskpack-lint.sh`
整合前模式、`tools/patch-replay.sh`)→ **主 session 走 `ab.py` 對全數題重驗**(子代理回報不是結論)
→ audit → commit。動到共用程式(`ab.py`/`verify.sh`/`audit-offline.sh`)的項目不派。
**新閘必附負控**;改整合前閘後跑 `bun tools/dispatch.ts selftest`。

## 驗收標準(改動完成 = 全部成立)

**新增任何 audit 檢查 / 產生器**:純 bash 3.2 + awk、不假設容器有 git / python;awk 不用 `for (x in array)` 拼字串
(順序因 awk 實作而異 → `sort` 定序);寫完在 Linux 容器跑一次 `tools/audit-offline.sh`(2026-12-27 兩個檢查只在容器紅)。

0–3 可用 `tools/baseline.sh local` 一鍵跑完(0 = L1 proven 儀器層,紅則 exit 4 不跑下層)並自動對 commit 版 baseline 做 suite diff:
1. `tools/verify.sh` 全綠(兩平台;閘數以 `tools/verify-gates.sh count` 為單一真相,現為 141)。
2. `tools/regression.sh` 兩平台 0 FAIL(重跑與 baseline 一致;速度數字僅供相對對照)。
   baseline doc(`docs/regression-baseline-<os>-<arch>.md`)隨改動一起 commit — doc git 欄
   記當時 commit,`tools/baseline.sh report` 可查新鮮度。
3. `tools/audit-offline.sh` 通過(有新的網路抓取路徑 = 違反離線契約;追蹤了可重建檔
   — 工具/run 會重生的產物如 results.xml、.pyc — 同樣紅燈,可重建的不進 git;教訓帳本
   `docs/lessons.tsv` 契約不過 — 失效無落點、`open` > 0 — 同樣紅燈)。
4. 新增的坑**當場寫進** `docs/pitfalls.md`(症狀 → 根因 → 修法三欄)。

## Git 慣例

- 主題行英文、總結式;細節用 bullet(參考 `git log --oneline -8` 的既有風格)。
- vendor 來源樹進 git(本 repo 的契約);`_builds/`、`output/`、`_toolchain/`、
  `_libs/`、`vendor/tarballs/` 皆 gitignored。

## 文件地圖

| 文件 | 用途 |
|---|---|
| [docs/MVP.md](docs/MVP.md) | 各 Phase 範圍/放棄清單/成功判準 |
| [docs/repo-layout.md](docs/repo-layout.md) | repo 體積量測/減肥計畫/凍結帶 vs 活躍帶拆分模型 |
| [docs/pitfalls.md](docs/pitfalls.md) | 坑索引(症狀 → 根因 → 修法;**動工前必掃**) |
| [docs/offline-rebuild.md](docs/offline-rebuild.md) | 各組件離線建置法 |
| [docs/upstream-notes.md](docs/upstream-notes.md) | oss-cad-suite 上游架構與取捨 |
| [docs/pdk-evaluation.md](docs/pdk-evaluation.md) | sky130/gf180 vendoring 評估 |
| [docs/external-repos.md](docs/external-repos.md) | PDK / cross toolchain external repo 規則、介面契約、RISC-V toolchain 規劃 |
| [docs/todo.md](docs/todo.md) | TODO 清單(逐項可勾;完成即刪列)|
| [docs/handoff.md](docs/handoff.md) | 最新交接文件(現況、驗證證據、一定要知道的事、待辦與待決策;每次交接整份覆寫)|
| [docs/agent-benchmarks.md](docs/agent-benchmarks.md) | agent IC 設計 benchmark 查證、差距矩陣、評測 harness / 自我改進迴圈設計 |
| [docs/agent-ic-baseline.md](docs/agent-ic-baseline.md) | **Agent IC 自動化基線帳本**(have / can-have / out-of-wall;基線定義)|
| [docs/benchmark-collect-plan.md](docs/benchmark-collect-plan.md) | **Benchmark 全量收集計畫**(collect-first;CB0–CB5:已收 ≠ 已驗機判、商用工具題「收但不跑」`requires:`、開源工具補齊下載表、量測面分層)|
| [docs/self-improve-plan-v1.md](docs/self-improve-plan-v1.md) | 自我改進迴圈計畫(反思 / 失敗分類學 / SL0–SL5 迭代)|
| [docs/self-improve-plan-v2.md](docs/self-improve-plan-v2.md) | 自我改進迴圈 v2(SDL0–SDL5):進料帳本 → proven / smoke / regression 三層 → 閘登錄 + 可追溯矩陣 → skill 發展 → builder skip 閘 |
| [docs/lessons.tsv](docs/lessons.tsv) | **教訓帳本**(機讀;每列失效 → tool / skill / pitfall / debt;`tools/lesson-lint.sh` 把關、`tools/eda-retro.sh` 收尾進料)|
| [docs/coverage.md](docs/coverage.md) | **覆蓋矩陣**(自動生成,勿手改:工具鏈段 × verify 閘 × regression suite × taskpack × skill;空格 = 登記的缺口)|
| [docs/agentbench-glm54-probe.md](docs/agentbench-glm54-probe.md) | GLM-5.4 探針報告(第一個 agent 能力分數 + runner 契約實測調參 + 回饋重試實測 §8:37 → 49/63 + 工具迴圈實測 §9:同 14 題 0/14,瓶頸 = 每步思考量)|
| [docs/regression-baseline-*.md](docs/regression-baseline-darwin-arm64.md) | 兩平台回歸 baseline |
| [docs/handoff-rust-iteration2.md](docs/handoff-rust-iteration2.md) | **給 rust session 的交接簡報**(LICENSE / LICENSES.tsv+lint、§1b rule 3 放寬措辭、Step 6 sparse checkout 規格;rust 樹由該 session 改)|
| [docs/iteration2-plan.md](docs/iteration2-plan.md) | **repo 家族 iteration 1 復盤 + iteration 2 開發計畫**(A 工具硬化 → Step 5 → rust 交接 → 命名債 → CI;未執行,待核可)|
| [vendor/MANIFEST.txt](vendor/MANIFEST.txt) | 所有 vendored 來源的 pin 記錄 |
| [vendor/LICENSES.tsv](vendor/LICENSES.tsv) | 所有 vendored 來源的授權(人工確認;spdx + 證據檔;`tools/license-lint.sh` 把關)|

---
name: eda-linux-docker
description: Linux 離線建置驗證的容器層 — 前置映像產製(階段一觸網合法)、斷網全測(階段二 network none)、u22+gcc13 標準環境、測試樹 volume 治理、ccache 迭代。觸發時機:備/重建 linux 驗證映像、跑或迭代 linux 離線全測、新增第三平台變體(u22/u24/RH8)、清測試樹磁碟、docker volume/映像相關疑難。
---

# eda-linux-docker — Linux 離線驗證容器層

與 `eda-baseline` 的分工:那支管**驗收判準與 baseline 動線**,這支管**跑判準的容器、
映像與測試樹**。核心腳本 `tools/test-linux-docker.sh`(驅動層 `tools/baseline.sh linux`)。

## 環境實況(M5 Max + OrbStack,2026-12-13 實證)

- docker CLI 接 **OrbStack**(context `orbstack`,非 Docker Desktop);容器一律
  `--platform linux/arm64` 原生無模擬;動態磁碟 — `docker volume rm` 後空間自動還給 macOS
- 兩段式:**階段一**(觸網,合法)從 base 映像 apt 前置 → commit 成 staged 映像;
  **階段二** `--network none` 跑 build→verify→regression→audit(離線契約只綁階段二)
- 效能事實:bind vs volume **建置 wall time 無顯著差異**(virtiofs 對 compile-bound 沒罰);
  volume 的價值 = 可靠性(pitfalls「/tmp 共享目錄損毀」)+ 同步 2.3x;**迭代提速靠 ccache
  (暖迭代 23x,命中率 95–97%;判準全測勿開)**

## 標準環境與變體(2026-12-14 起)

| target | base | 編譯器 | staged 映像 | 測試樹 volume |
|---|---|---|---|---|
| `u22gcc13`(**標準**,對齊公司落地機 Ubuntu 22)| ubuntu:22.04 | gcc-13.4(PPA)| `oss-eda-ubuntu-prereq-u22gcc13:1` | `eda-linux-u22gcc13`(**暖用**)|
| `u24`(舊基準退路)| ubuntu:24.04 | gcc-13.3 | `oss-eda-ubuntu-prereq:5` | ad-hoc |

- **從頭重建映像**:`bash .agents/skills/eda-linux-docker/make-u22gcc13-image.sh --force`
  (重現路徑,隨 skill 走、進 commit)或 `REBUILD_IMAGE=1 tools/baseline.sh linux`
- **gcc-11(jammy 預設)實證不可行(2026-12-14)**:54/57 組件可建(含 openroad/yosys/
  ortools),唯 **xls 必炸** — abseil `NoDestructor` brace-init overload ambiguous
  (`xls/ir/ir_scanner.cc`;gcc-13 無事,log 存檔 `_builds/u22-gcc11-xls.log`)→
  u22 變體**必須配 gcc-13**,不要省 PPA
- **映像契約**:刻意無 python3 / cmake / bzlib.h(套件自建 CPython/cmake/bzip2)—
  階段二前置檢查會驗;**任何新變體映像必須維持**

## 常用命令

```bash
tools/baseline.sh linux                        # 標準全測(u22gcc13,暖樹;tmux)
BUILD_START=<comp> tools/baseline.sh linux     # 中斷續建
LINUX_TARGET=u24 tools/baseline.sh linux       # 退回 24.04 舊基準
# 迭代(秒級~分鐘級;過渡期 test-linux-docker.sh 未含 preset,IMAGE/STAGED 要明確給):
IMAGE=ubuntu:22.04 STAGED=oss-eda-ubuntu-prereq-u22gcc13:1 \
  PHASES=build BUILD_ONLY=<comp> USE_CCACHE=1 WORKDIR=volume:eda-linux-u22gcc13 \
  tools/test-linux-docker.sh
# 冒煙(秒級,驗掛載/映像;PHASES=none 只跑前置檢查):
PHASES=none WORKDIR=volume:eda-linux-u22gcc13 tools/test-linux-docker.sh
# 從 volume 撈報告(不落 macOS 盤):
docker run --rm -v eda-linux-u22gcc13:/work ubuntu:22.04 \
  cat /work/docs/regression-baseline-linux-arm64.md > <目的地>
```

## 映像產製三雷(u22+gcc13 實錄,腳本內均有註解)

1. `add-apt-repository` 需要 **gnupg**(最小 base 映像沒有 gpg-agent) (*2026-12-14 u22gcc13 映像產製;`tools/test-linux-docker.sh` 階段一*)
2. `update-alternatives`:**c++/cc 已是 master alternative,不能互當 slave** — (*2026-12-14 映像建置實證;`.agents/skills/eda-linux-docker/make-u22gcc13-image.sh`*)
   cc/c++/gcc/g++ 各自 `--install <link> <name> <target> 100` 加高優先項
3. **software-properties-common 以 python3 實作** → apt 依賴拖進 python3,違反契約 → (*同上;閘:容器前置檢查「python3 不應存在」— `tools/test-linux-docker.sh`*)
   PPA 註冊 + gcc 裝完後 `apt-get purge python3 && apt-get autoremove --purge`
   (gcc-13 本身不依賴 python),腳本尾端斷言 python3 不存在

## 操作鐵則(痛點實錄)

- **IMAGE/STAGED 成對給**:`IMAGE=ubuntu:22.04` 單獨換不會生效 — STAGED 寫死且已存在時
  階段一被跳過,**你會用錯基底測半天而不自知**
- **一顆 volume 一個 ABI**:換編譯器/glibc(gcc-11 / gcc-13 / u22 / u24)絕不混用同一棵
  暖樹 — `output/stage` 產物與 ABI 綁定,混用 = 汙染
- **動 volume 前先 `docker ps`**:確認沒有其他容器掛同一顆(同步/build 互踩事故實錄;
  唯一倖免原因是兩個 commit 對消費檔案零差異 — 靠運氣不算防守)
- **長跑運行中絕不改它正在讀的腳本**(bash 逐塊讀;詳見 pitfalls「長跑進行中編輯該腳本」)
- **改 docker run 參數逐項對照原版**:掉 `-w /work` → 相對路徑 ENOENT,且 probe 用絕對
  路徑、smoke 用 PHASES=none 都看不出來;`-v` 的 flag 與 value 分開寫 — 單一 argv
  `"-v X"` 會被 Go pflag 解析成 value=` X`(含前導空格)→ invalid volume name
- **export 進建置環境的旗標一律前綴化**(`USE_CCACHE`,不用 `CCACHE`):autoconf 的 prog
  檢查吃同名 env override(展開含「Let the user override the test」)— magic 實證:env
  `CCACHE=0` 被當成 ccache 程式名 → `CC="0 gcc"` 全炸;症狀辨識 = 命令開頭多出莫名
  token + 特徵檢測值全是 fallback(詳 docs/pitfalls.md)

## 磁碟治理(2026-12-14 使用者指示)

- **標準樹暖用,不每次從頭浪費**;非標準/ad-hoc volume GREEN 後 `baseline.sh linux`
  自動清(RED 時樹保留供診斷/續建);`KEEP_LINUX_TREE=1` 一律保留、`=0` 一律清
- 留下的報告產物 = baseline doc(`docs/`)+ 驅動端 log(`_builds/*.log`);樹本體
  (~20G+)不留;ccache volume(0.x GB)恆留
- 自訂流程(直接驅動 test-linux-docker.sh,如第三平台實驗)清理由驅動端負責:
  容器退出後**先撈報告**再 `docker volume rm <vol>`
- 教訓:多顆大樹並存(23G+20G+實驗樹)= 磁碟爆炸主因 — 同時只允許標準樹 + 一顆
  進行中的實驗樹

## 標準樹 bootstrap(全新 volume 的完整動線)

1. `git archive` 同步 tracked 檔(`baseline.sh linux` 自帶) (*2026-12-20 全新 volume mirror 全空實證;`tools/tree-snapshot.sh seed-volume`*)
2. **播種 `vendor/external/`** — untracked external repo mirror(~1.1G),`git archive` (*同上;閘:`tools/tree-snapshot.sh verify-volume` fail-closed*)
   永遠帶不進;不種則 klayout/pdk-sky130 炸「缺 mirror」:
   ```bash
   tar -C <主工作區>/vendor/external -cf - . | docker run --rm -i -v eda-linux-u22gcc13:/work \
     ubuntu:22.04 bash -c 'mkdir -p /work/vendor/external && tar -x -C /work/vendor/external'
   ```
3. RED 時續建 = `BUILD_START=<失敗組件> tools/baseline.sh linux`(**同一 LINUX_SRC_REF**);
   只驗不建 = `PHASES="verify regression audit"`
4. watcher 紀律:**每輪跑用全新 log 檔** — append 式 log 的舊 `EXIT=` 行會讓 (*2026-12-20 雙 \$(date) 展開 → log 與 EXIT 行落進不同檔;`tools/eda-run.sh`*)
   `grep -q '^EXIT='` watcher 誤觸(實錄)

## 新增第三平台變體的配方(RH8/UBI8 待做)

1. 選 base(= 離線機 glibc floor;RH8 = glibc 2.28)+ 編譯器來源(階段一觸網合法: (*u22gcc13 先例;`.agents/skills/eda-linux-docker/make-u22gcc13-image.sh`*)
   apt/PPA;RH8 = gcc-toolset-13 SCL)
2. 照 `make-u22gcc13-image.sh` 寫 `make-<variant>-image.sh`(前置 + 編譯器 + 三雷迴避 + (*三雷 = update-alternatives / python3 拖入 / mktemp 可攜性 — `docs/pitfalls.md` Linux 容器節,2026-12-14 / 12-21*)
   契約自檢 python3/cmake/bzlib)
3. **STAGED 用自家 tag** — 與既有 tag 撞名 = 階段一被跳過、測錯基底 (*標準樹 volume 暖用 — 2026-12-14 使用者指示;`tools/baseline.sh linux`*)
4. **獨立 volume**(ABI 隔離);GREEN 後依磁碟治理清 (*閘:`tools/audit-offline.sh` 在容器內跑 — 2026-12-21 mktemp 可攜性實證*)
5. RH8 差異:gcc-toolset-13 的 cc 在 `/opt/rh/gcc-toolset-13/root/usr/bin`(SCL),
   alternatives/PATH 策略與 PPA 不同,要另驗證;參考 `docs/external-repos.md` 與
   company-runtime 約束

相關:`eda-baseline` skill(判準動線)、`tools/test-linux-docker.sh` 檔頭(環境變數總表)、
`docs/pitfalls.md`(含 u22gcc13 映像三雷與長跑編輯坑)、`_builds/u22-full.log`(gcc-11
實驗紀錄)。

## 長跑與 resume 協定(2026-12-21 起,細節見 `eda-long-run-protocol`)

- 啟動只用 `tools/eda-run.sh <what> <cmd...>`(tmux + 單一 log + `EXIT=` 標記 + ledger);
  resume / 開工第一步 `tools/eda-resume.sh`(exit 3 = 有工作在跑,不得重啟)。
- 要驗未 commit 的工作:`LINUX_SRC_REF=WORKTREE tools/baseline.sh linux`(暫存 index 快照;
  預設 HEAD 會把 in-flight 檔案覆蓋回 commit 版 = 測錯樹)。
- `baseline.sh linux` 現在同步後自動補 submodule mirror 並做消費端驗證
  (`tools/tree-snapshot.sh seed-volume` / `verify-volume`:0 AppleDouble、mirror 齊、in-flight 雜湊一致)。
- doc git 欄帶 `(HEAD+worktree +wt:<tree>)` 註記時,代表測的是未 commit 的工作樹。

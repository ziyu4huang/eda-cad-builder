# 交接文件 — 2026-12-20 上午(v3 歷史壓縮 + 「可重建檔不進 git」閘落地後)

> 給下一位接手的人 / agent(任何 harness 皆可)。先讀這份,再讀 [AGENTS.md](../AGENTS.md)、
> [docs/todo.md](todo.md) §F 與 [docs/agentbench-glm54-probe.md](agentbench-glm54-probe.md) §10–§12。
> 文件與程式碼衝突時以程式碼與 `git log` 為準。本檔每次交接整份覆寫(不累積歷史版);
> 上一版在 commit `ed29cdcf1`。

## 1. 一句話現況

repo 完成 **v3 歷史壓縮**:origin/main = `ed29cdcf1` = baseline root `16a800edb`(全史
squash 成單一 root)+ 1 個衛生 commit(可重建檔閘),已 force-with-lease push、**無備份**
(沿用 12-13 裁示)。新鐵則「**可重建的檔不進 git**」已落 `tools/audit-offline.sh` 模式閘,
audit 全綠。agent 面現況不變:toolloop-4 = 4/14、63 題面 53/63、**沒有任何 agent 在跑**、
無 tmux 殘留。

## 2. repo 層狀態

| 項目 | 狀態 |
|---|---|
| 歷史 | `16a800edb`(root:「oss-eda-suite monorepo baseline (squashed from 93e3d7840, 2026-12-20)」,rev-count 1,tree = 舊鏈末 commit 全等 → 衛生 commit 前樹僅差 results.xml 除名)+ `ed29cdcf1`(audit 閘)。v2 之後所有 benchmark 收錄(CVDP/VeriScope/ADB/RTLLM/fftw)與 submodule 轉換全在 root 內 |
| 遠端 | `origin/main = ed29cdcf1`(ls-remote 驗證);舊鏈(62af2a8e0 及更早)已覆蓋,**舊史無任何備份** — 舊 clone 一律重新 clone(fetch 會 non-fast-forward) |
| submodule | `vendor/external/klayout`(3b0ca775)、`vendor/external/sky130`(0469eab4)— 各自**已是單 commit、與遠端同步、fsck 乾淨**;`.git/modules` 439M 是必要內容(87M+352M),無 GC 空間;gitlink 無需動 |
| .git | **812M** = pack 353.5M(主 repo 最小態)+ 439M submodule modules + 19M index;fresh clone 成本 = 主 repo 353M + submodule 450M(fresh clone 驗收全綠) |
| verify / baseline 新鮮度 | 本輪改動 = git 層(history rewrite、results.xml 除名)+ audit 腳本 + builder die 訊息**文字** + docs — **建置面零變更**,verify/regression 不重跑;上一綠:darwin 102/0/0(`_builds/verify-tl4-docs.log`)、兩平台 GREEN @ 舊史 `5d9d4c218`(樹等價)。⚠️ baseline doc 的 git 欄記的舊 commit 已不在新史,`baseline.sh report` 會顯示過時 — 屬預期,下次全量 baseline 自然重生成 |
| audit | `tools/audit-offline.sh` **EXIT=0 全綠**(含新閘);順手修掉 klayout/pdk-sky130 die 訊息誤觸零網路 pattern 的既有破損 |
| 未 commit | 無(git status 全淨;results.xml 已除名 + `/results.xml` 進 .gitignore,之後它只會以 ignored 暫存在工作樹) |

## 3. 這一輪做了什麼(v3,2026-12-20 上午)

1. **確認既有 squash**(01dca53f4,tree `2179e63c0` 與來源全等)→ results.xml 除名 +
   gitignore,amend 進 root → `16a800edb`。
2. **清殘留**:worktree `~/.zcode/worktrees/7d79/eda-cad-builder`(2.0G 舊史樹)+ branch
   `u22gcc13-linux-verify`(8873c2125 = 舊史 commit,握舊物件擋 GC)已移除。
3. **GC**:reflog 260 條 → 0、loose 17 → 0、worktree metadata 清除;`git fsck --full` 零輸出。
4. **push**:`--force-with-lease` 62af2a8e0 → 16a800edb,無 bundle(使用者裁決)。
5. **新鐵則落地**(使用者明示):可重建/工具會重生的檔案絕不進 git。掃描抓到真違規
   `vendor/src/pyyaml/.../__pycache__/*.pyc`(本機建置殘留)、`vendor/src/lemon/lemon/.DS_Store`
   — 均刪;`tools/audit-offline.sh` 加模式閘(pyc/pycache/results.xml/.DS_Store 全域、
   o/a/so/log/orig 非vendor;非 git 環境 SKIP),首跑即抓到 lemon `.DS_Store`,證明閘有效。
   AGENTS.md(常用命令 + 驗收標準 3)、pitfalls.md 已記;`.gitignore` 補
   `*.pyc`/`*.orig`/`*.rej`/`*.swp`/`nohup.out`。commit = `ed29cdcf1`(fast-forward push)。
6. **判定過但沒刪的**:`vendor/src/analoglayoutworld-fixture/analoglayoutworld-main.tar.gz`
   (21.5M)— 不是 waste,是 todo §F 收錄計畫的**版本快照**(上游 main 重抓會漂移);
   判定可刪前先查 `docs/todo.md` 的收錄計畫,引用可能在計畫裡不在腳本裡。

## 4. 一定要知道的事

- **可重建檔不進 git**:執法點 = audit-offline.sh 閘,不靠人記;vendored 上游測試資料、
  `-fixture` 來源快取(鐵則 3 慣例)、`tests/` fixture 資料檔不算違規。
- **squash 慣例**:先驗 `git rev-parse HEAD^{tree}` 與來源全等(commit-tree reuse)才動;
  push 一律 `--force-with-lease`;無備份是既定常態,不要再問。
- **量法陷阱(持續有效)**:`git pack-objects --revs` / `rev-list --objects` 是歷史 closure,
  量樹快照用 `git ls-tree -r -t HEAD | awk '{print $3}' | sort -u | git pack-objects`。
- **_builds 15G 經裁決保留**(2026-12-20):刪了重編會原樣長回來、峰值更大只賠工時;
  probe 1.2G(toolloop 證據)本來就不可覆寫。
- agent 面鐵律(pitfalls):headless ZCode 派不了 GLM-5.4 → DSH subagent 路由;子代理並發
  上限 2;絕不重跑 `_builds/probe/tl_prep.sh`(rm -rf 舊證據)。

## 5. 環境重現要點

- 一律 bash;工具在 `$STAGE_ROOT/bin`(`bash -c 'set +e; source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH"; …'`)。
- 容器內跑 `ab.py` 要帶 `LD_LIBRARY_PATH=/work/output/stage/lib`;Linux 全測帶 `BUILD_NPROC=9`。
- 長跑掛 tmux;查進度用 DSH plugin 工具 `eda_runs_status` 或 `tail _builds/<what>.log`;
  log 尾 `EXIT=` = 完成標記。本 session 結束時 tmux 殘留:**無**。
- 新 clone 後:`git submodule update --init vendor/external/klayout vendor/external/sky130`
  (builder 的 die 訊息會提示;external mirror 缺時消費組件不在建置閉包,audit 記 SKIP)。
- toolloop 派工(下次實驗):DSH subagent + `dsh-plugins/tl4-llm-config` 安裝
  (`subagent-model-selection-settings` enabled,route = zai/glm-5.4;`reasoningEfforts high`);
  **實驗後移除 bundle 還原政策**。
- 單題看回饋:`ab.py verify <pack> <solution> --results <dir>` → `ab.py feedback <pack> <run dir>
  --level assert`(失敗情境段;`--no-trace` 關 VCD)。

## 6. 待辦(建議順序)與待決策

| # | 項目 | 說明 | 狀態 |
|---|---|---|---|
| 0a | **RTL-BenchLS 收錄 ✅** | Direct 603 題(`taskpack/rtlbenchls/`;選題 692 → 雙向自檢拒收 89);官方評分器原文 + Yosys 內建 read_slang;全數題 ab.py 正控 PASS / 起始檔 FAIL;verify 抽樣閘 ×2(128 → **130 項**,只在 darwin 驗過)。copyleft 來源(basic_verilog 709 題等)要收需另案裁決 | 完成(本 commit)|
| 0b | 自造 ORFS 調優題(依據 ORFS-Agent)| gcd 太小(3.0 ns 下沒有配置能同時過時序又優於預設)。riscv32i:上游預設 6 ns 所有配置都不過時序(WS ≈ −0.86);放寬到 8 ns 後預設 WS +0.243 / 面積 4456.8,而 `CELL_PAD_IN_SITES_GLOBAL_PLACEMENT = 2` 面積 3783.6(−15%)且 WS +0.246 → **可行**(單次 flow 4–7 分鐘)。`tools/agentbench/orfs_tune_verifier.py` + `verifiers/orfs-tune.sh` = 未接線的原型(不在 ab.py / verify 內)。待裁決:要不要做;做的話閾值、正控(該配置)/ 負控(預設配置)、verify 閘的執行時間都要先定 | 掃描完成,待裁決 |
| 0c | slang 的 Linux 建置驗證 | 2026-12-20 只在 darwin arm64 驗過(271 秒、verify gate ×3);兩平台全量驗證時補 | 待兩平台輪 |
| 1 | runner 端修法落地(sc 範本) | 額度剩 ≤2 保證末次 compile + `sc spice` 帶結構閘;改完 selftest 加斷言、兩平台全量 verify | (已由使用者確認與打包無關,延後) |
| 2 | feedback 失敗情境段加「判定時機」語義 | 斷言行號 / 觸發邊緣一行;不改判定面;對 String_to_ASCII 型退步直接有效 | 未開始 |
| 3 | toolloop-5(同 14 題、只加 #1+#2) | 併發 2;判讀與 tl4 對照 | 待 #1/#2 |
| 4 | §G ADB agent 面 50 題 / RTLLM 40 題 | todo §G;成本高,先壓單題成本 | 未開始 |
| 5 | SL5-b ④ 殘項 | 單回應輸出上限 / 工具呼叫硬上限由 runner 端強制 | 未開始 |
| 6 | `output/` 三個舊 tarball 共 761M | `pack.sh` 可再生(20261215 suite 413M / base 284M / 20261210 64M) | **待你決定**(不刪也不礙事) |
| 7 | toolloop-3 剩 8 題 | 建議不續跑;工作目錄可清(保留 ledger / wave map) | 待你決定 |

非本 repo 範圍備查:`~/.zcode/worktrees/6217`(3.3G)= jmcomic-downloader(另一專案的
session 殘留),未動。

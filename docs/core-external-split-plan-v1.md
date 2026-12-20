# Core / External 切分計畫(v1)

> 2026-12-13 初稿。回答兩個問題:(1) 什麼進 main repo(core)、什麼切 external repo,
> 判準是什麼;(2) 把判準套到目前還缺的每一項(gdsfactory、Nangate45、cocotb 2 +
> pytest、klayout CLI、RISC-V GCC cross、benchmark 題目資料…),逐項給建議與觸發條件。
>
> 上位文件:[external-repos.md](external-repos.md)(契約與既有實績)、
> [agent-benchmarks.md](agent-benchmarks.md) §2/§3.4/§6(需求面)、
> [repo-layout.md](repo-layout.md)(體積模型)、[todo.md](todo.md)(執行佇列)。

## 0. 心智模型(一句話)

> **core 賣的是「一條可從原始碼離線重建、單一 streamlined 的工具鏈」** — 凡是
> `prepare_src` + 編譯/純複製就能從零長出來、體積可控的,進 core。
> **external 是「可離線搬運的資料/產物倉」** — 用 commit pin + manifest 保證可重現,
> 但本質是搬運,不是建造。

離線契約對兩者一視同仁(鐵則 1):external 不是「可以在線」,是「體積/本質不適合進
core git」;消費端(builder)只讀本地 mirror,缺失即 die 帶指引,audit 對 pin 獨立驗。

## 1. 判準

| 類別 | 主判準 | 輔判準 | 去處 | 用的模子 |
|---|---|---|---|---|
| 工具原始碼 | 能從源離線重建(兩平台)| 來源 ≤ ~100 MB | core(`vendor/src`)| 57 個既有組件 |
| PDK / 資料 | **本質 = 純資料、零編譯** | 大(數百 MB)→ external;**小子集可進 core**(asap7 fixture 先例)| 大→external `pdk-<name>`;小→core(`tests/` 或 share)| asap7 trimmed fixture(core)、pdk-sky130(external)|
| 預建產物 | **無源可建**(wheel / 官方 binary)| 任何體積 | external | klayout wheel |
| 重型工具 | 來源 > ~100 MB,或安裝產物巨大 | 建置綁 host(libc)| external「存來源 + 建置腳本」| toolchain-riscv 規劃(external-repos.md §4)|
| benchmark 題目 | 轉錄後的公開題小包 | 原始集(HF/GB 級)不進 git | core 只收 `taskpack/` 轉錄;原始集用 fetcher 按需抓 | 鐵則 3(網路機產生器 → 成品 commit)|

體積門檻(~100 MB)的來由:core 樹快照 302 MiB,單一組件吃掉三分之一以上就破壞
partial clone 的意義。門檻主要規範「工具源」;**資料類以本質為主判準** —
10 MB 的 Nangate45 平台資料放 core 不違反契約(見 asap7 先例)。

## 2. 為什麼 klayout / pdk-sky130 在 external(既有決策的完整理由)

| Repo | 理由 |
|---|---|
| `pdk-sky130`(391 MB)| ① 純資料零編譯,沒有「從源重建」概念;② 體積會讓樹快照翻倍;③ 獨立授權主體(Apache-2.0);④ 更新節奏脫鉤(PDK 幾月一版 vs 工具幾週,分開 pin 不互相綁架);⑤ 多消費者(ORFS platform / Magic tech / KLayout layers / ngspice models 同一份)|
| `klayout`(91 MB,4 wheel)| ① 預建二進位,無源可建(源 371 MB 又超標);② 契約「兩平台可從源重建」對預建產物不成立,只能 sha256;③ 100 MB 門檻貼邊 |

## 3. 逐項決策建議(v1;每項給「去處 + 模子 + 觸發條件」)

| # | 項目 | 建議去處 | 模子 | 理由 | 觸發條件 / 時點 |
|---|---|---|---|---|---|
| 1 | **cocotb 2.0.1 + pytest**(E4)| core(pypkgs),**先不動** | pypkgs sdist 源裝 | 純 python、幾 MB、可源建 → 本質是 core 料 | 先 variants 並存鑑別(CVDP 轉錄後);消解結果若是「升 core」才動 pin(§3.3 守則:不為單一 benchmark 改 core pin)|
| 2 | **LibreLane**(TicTac 用)| core | ORFS whitelist 模子(slim 複製)| python flow 層、純腳本零編譯、呼叫 OpenROAD/KLayout — 同 ORFS 切法 | TicTac 轉錄開工時;先量 whitelist 後體積(預期 < 30 MB)|
| 3 | **Nangate45** | **先 core 小子集;需求擴大再 external** | asap7 fixture 先例 / pdk-sky130(後備)| ORFS platforms/nangate45 僅 10 MB → core 即可;完整版圖集/多 platform 需求出現才切 `pdk-nangate45`(名字已預留)| PDAgent 開放版或 Flux 系轉錄時 |
| 4 | **gdsfactory** | **先試 core(pypkgs);卡在 C 依賴就 external** | pypkgs → 不行則比照 klayout | 核心純 python;依賴鏈若拉進 GDAL/rtree 等需編譯的,體積/建置風險升級 | AnalogLayoutWorld 類題目真的要跑時(Phase 後段;repo 未開源,急迫性低)|
| 5 | **klayout CLI(B5)** | **併入現有 klayout external repo** | external「存產物或存來源 + core 放 builder 腳本」| 官方 binary = 預建產物;源建 without-Qt = 源 371 MB 超標 — 兩條路都歸 external | B5 開工(todo 動線 E1 之後);決策點:官方 binary(要 Linux arm64 + darwin arm64 兩包)vs 源建(2-4 小時編譯 × 2 平台)|
| 6 | **RISC-V GCC cross(D3)** | external(`toolchain-riscv`)| external-repos.md §4.3 已定:「存來源 + 建置腳本」,沿用 builder/common.sh 慣例 | 源 ~180 MB 超標 + 產物數百 MB;建置綁 host libc | **R0 組譯器進 core(數百行 python)** — D1 先行;R2 GCC 等有 C 程式需求(Phase 9 後段)|
| 7 | **benchmark 題目資料**(CVDP 783 題、VeriScope、VerilogEval…)| core 只收**轉錄後 taskpack**;原始集不進 git | 鐵則 3 + agent-benchmarks §4.2 | 原始集 GB 級=資料;轉錄包小、可驗 hash、可離線重現 | E1 harness 骨架起,隨 AB1/AB2 逐 bench 增 |
| 8 | **FakeRAM / PicoRV32 / 其他 DUT** | core fixture | tests/ fixture | 小 RTL/模型,性質同 tests/ 既有 | 各 bench 轉錄時隨題走 |
| 9 | **私有題 / reference** | **哪裡都不進**(§6 不做清單)| — | 授權 + 汙染防線 | 永不 |

## 4. 新項目出現時的決策流程(五問)

1. **能從源離線重建嗎?**(不能 → external「存產物」模式)
2. **本質是資料還是工具?**(資料 → 依體積分流;小資料 fixture 可進 core)
3. **體積多大?**(源 > 100 MB 或產物巨大 → external)
4. **授權與更新節奏跟工具鏈同步嗎?**(獨立主體/節奏 → external)
5. **單一消費者還是多家共用?**(多家共用且獨立演進 → external)

任何一問答到 external,就走既有契約:`vendor/EXTERNAL.txt` pin + manifest.sha256 +
fetch-external.sh + builder die 帶指引 + audit 獨立驗。**新 external repo 一律單一快照
歷史**(上游更新 = squash 一個 commit;舊版靠 pin 舊 commit 的 bundle,不留整條歷史)。

## 5. 守則(既有偏好,重申)

- 單一 streamlined 工具鏈;多版本並存只是鑑別差異的暫時腳手架(§3.3),消解即拆。
- >100 MB 或預建二進位一律 external;不為單一 benchmark 改 core pin。
- EDA 工具不需要 GCC cross;軟體工具(RISC-V)由小到大分級(R0 core → R1 binutils
  core 候選 → R2 GCC external optional)。
- 不把 benchmark 私有題/reference 解放進 repo;不自創題充數;harness 不觸網。

## 6. 執行順序建議(與 todo.md 動線對齊)

| 序 | 事 | 對應 |
|---|---|---|
| 1 | D1 R0 組譯器進 core | 本計畫 #6 的 core 部分 |
| 2 | E1 harness 骨架(taskpack/ 契約先行)| 本計畫 #7 的目錄契約 |
| 3 | E4 cocotb 2 + pytest 鑑別 | 本計畫 #1(variants → 決定升 core 或 harness 層)|
| 4 | B5 klayout CLI(併入 klayout external)| 本計畫 #5 |
| 5 | Nangate45 / LibreLane / gdsfactory | 各自的觸發條件到了才動(轉錄對應 bench 時)|

## 7. v1 已知不足(給 v2 的改進方向)

- 體積數字部分憑記憶(Nangate45 10 MB、LibreLane 預估),v2 應實測或標「未驗」。
- klayout CLI 的兩條路(官方 binary vs 源建)缺體積/授權/平台覆蓋的對照表。
- gdsfactory 的依賴樹沒有實查(純 python 到哪、C 依賴從哪開始)。
- 缺「external repo 命名與切分粒度」的原則(一個 PDK 一個 repo?還是多 PDK 一 repo?)
- 缺與 repo-layout.md 體積模型的量化勾稽(各方案對樹快照/clone 的影響預估)。

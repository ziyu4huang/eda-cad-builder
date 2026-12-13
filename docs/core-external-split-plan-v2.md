# Core / External 切分計畫(v2)

> 2026-12-13。取代 [core-external-split-plan-v1.md](core-external-split-plan-v1.md);
> v1 §7 自列的不足(Nangate45/LibreLane 體積憑記憶、gdsfactory 依賴未實查、klayout CLI
> 兩路無對照表、缺命名粒度原則、缺樹快照勾稽)本版逐項補齊。查證日 **2026-12-13**:
> 能在 repo 內實測的已實測,repo 外的一手來源(GitHub API / PyPI JSON / klayout.de /
> 上游 pyproject、build.sh)逐項標日期;查不到實測值的標「**未驗**」(彙總 §10)。

## 0. 文件定位(避免重複腐爛)

本計畫是**一次性決策文件**:只放「判準 + 逐項去處決策 + 觸發/退場條件」。
內容歸屬:

| 內容 | 單一真相在哪 |
|---|---|
| 判準、命名粒度、五問(活文件)| 本計畫(§2/§4/§7);退役時併回 external-repos.md(§11)|
| external 介面契約、pin、fetch/audit/builder 動線、落地細節 | [external-repos.md](external-repos.md) |
| 體積量法、clone/squash 模型、樹基準重測 | [repo-layout.md](repo-layout.md) |
| 需求面(哪個 benchmark 要什麼)、差距矩陣、分階段 | [agent-benchmarks.md](agent-benchmarks.md) §2/§5 |
| 執行佇列與狀態 | [todo.md](todo.md) |

每項決策落地時:契約細節 → external-repos.md 對應節、需求結論 → agent-benchmarks.md §2
差距矩陣、待辦 → todo.md;本計畫該行縮成一行指向。全項落地後本文件退役(§11)。
repo-layout.md §1 的樹快照數字是 B1 口徑(2026-12-12),與本計畫 §3.1 的 2026-12-13 實測
口徑不同 — 上位文件重測更新時以 pitfalls.md 的量法為準,本計畫不代修。

## 1. 心智模型(一句話,沿 v1)

> **core 賣的是「一條可從原始碼離線重建、單一 streamlined 的工具鏈」** — 凡是
> `prepare_src` + 編譯/純複製就能從零長出來、體積可控的,進 core。
> **external 是「可離線搬運的資料/產物倉」** — commit pin + manifest 保證可重現,
> 本質是搬運,不是建造。離線契約對兩者一視同仁(鐵則 1);消費端只讀本地 mirror,
> 缺失即 die 帶指引,audit 對 pin 獨立驗。

## 2. 判準(v2 修訂)

| 類別 | 主判準 | 輔判準 | 去處 | 模子 |
|---|---|---|---|---|
| 工具原始碼 | 兩平台可從源離線重建 | 來源 ≤ ~100 MB | core(`vendor/src`)| 57 個既有組件 |
| **python 套件(pypkgs)** | **sdist 源建只靠 host cc + 已 vendor 的庫** | 純 python 幾 MB | core(`builder/pypkgs.sh`)| numpy 1.26 / cocotb(VPI C ext)先例 |
| python 套件(源建會卡)| 源建需要 **core 沒有的工具鏈或系統庫**(Rust / BLAS / GEOS / libgit2 / libxml2)| — | external wheel 倉(klayout 先例)| `MANIFEST.sha256` + install.sh |
| PDK / 資料 | **本質 = 純資料、零編譯** | 大(數百 MB)→ external;小子集可進 core | 大 → `pdk-<name>`;小 → core share/tests | asap7 fixture(core)、pdk-sky130(external)|
| 預建產物 | 無源可建(wheel / 官方 binary)或源超標 | 任何體積 | external | klayout wheel |
| 重型工具 | 來源 > ~100 MB,或建置綁 host(libc)| — | external「存來源 + 建置腳本」| toolchain-riscv 規劃(external-repos.md §4)|
| benchmark 題目 | 轉錄後 taskpack 小包 | 原始集(HF/GB 級)不進 git | core 收 `taskpack/`;原始集 fetcher 按需 | 鐵則 3(網路機產生器 → 成品 commit)|

**v1 → v2 的關鍵修正**:v1 把「能從源重建」當 python 套件的門檻,但 core 先例
(`builder/pypkgs.sh`)早已在做 **C 擴充的 sdist 源建**(numpy 1.26 setup.py、cocotb VPI
原地編譯)。真正的門檻不是「有沒有 C」,而是**源建要不要 core 沒有的東西**:
numpy 刻意走免 BLAS 的 `numpy.distutils` 路線才進得來;反之 BLAS/GEOS/Rust 這種
「要新增一條 vendor 庫線或非 C 工具鏈」的依賴 = 一票否決,走 wheel external,
不為單一套件開新的 C 庫 vendor 線。

體積門檻(~100 MB)沿用 external-repos.md §1;門檻主要規範工具源,**資料類以本質為主
判準** — 10 MB 的 Nangate45 平台資料放 core 不違反契約(asap7 fixture 先例)。

## 3. 事實查證(2026-12-13)

### 3.1 體積基準(本地實測)

| 口徑 | 數值 | 來源 |
|---|---|---|
| **HEAD 樹快照 fresh pack** | **316.96 MiB** @ `7d94963bb`(main,2026-12-13)| 本次實測:pitfalls.md「量法陷阱」的 `ls-tree \| pack-objects` 量法 |
| external-repos.md / v1 引用的 302 MiB | 減肥中口徑(較早)| external-repos.md §1 |
| repo-layout.md §1 的 352.53 MiB | B1 後口徑(2026-12-12)| repo-layout.md |

三個數字都對、日期不同;**本計畫一律用 317 MiB(2026-12-13 實測)**。其他本地實測:
`vendor/src/orfs` whitelist 樹 1.2 MB(無 `flow/platforms/` → Nangate45 無法本地重測,
見 §3.2)、`vendor/src/numpy` 71 MB、vendored ORFS 內附 `def2stream.py` 走 pymod。

### 3.2 Nangate45

- 本地 whitelist 樹無 `flow/platforms/` → **非本地重測**;引用 external-repos.md §5
  的既有實測:ORFS 26Q4 tarball 解壓後 `flow/platforms/nangate45` = **10 MB**
  (同表:asap7 221M、sky130hs 109M、sky130hd 20M、總 793 MB)。
- 判讀:v1 的「僅 10 MB」數字正確(來源非記憶而是 §5 表列);10 MB = 樹快照的 3%,
  全套進 core 不踩門檻。§5 貼邊單檔清單(98 MB LEF / 69 MB GDS)未列 nangate45,
  推測無貼邊檔(未驗,見 §10)。

### 3.3 LibreLane(librelane 3.0.17,原 OpenLane 2;Apache-2.0)

| 查證項 | 結果 | 來源(2026-12-13)|
|---|---|---|
| repo 體積 | 34.9 MB(GitHub `.git` 口徑;whitelist 後 python 包本體未盤點 → 未驗)| GitHub API `repos/librelane/librelane` |
| runtime 依賴 | click、cloup、pyyaml、rich、ciel(volare 後繼 PDK manager)、lxml、deprecated、`lln-libparse==0.56.*`、psutil、httpx、**`klayout>=0.29,<0.32`**、rapidfuzz、yamlcore、semver;python ≥3.10 | pyproject.toml(main)|
| **klayout pin 勾稽** | `>=0.29,<0.32` → 既有 external wheel **0.30.14 直接相容** ✓ | external-repos.md §3b |
| C 擴充依賴 | lxml(libxml2/libxslt)、rapidfuzz(C++)、psutil(C)—— 兩平台 cp312 wheel 覆蓋 ✓(PyPI 實查;lxml macosx 為 universal2)| PyPI JSON |
| 呼叫的外部工具 | yosys / openroad / opensta / magic / netgen / klayout —— **全部 core 已有** ✓;klayout 步驟走 pymod 或 CLI 未深查(未驗)| pyproject / 官方文件 |
| 離線契約風險 | `ciel` 會抓 PDK → 轉錄時必須導到本地 mirror(pdk-sky130),PDK discovery 介面未盤點(未驗)| — |

### 3.4 gdsfactory(main = 10.0.0rc1;`requires-python >=3.12,<3.15` ↔ stage CPython 3.12.16 ✓)

runtime 依賴實查(pyproject.toml @ main,2026-12-13;repo 56 MB / GitHub API):

- 純 python:typer、rich、loguru、pydantic-settings、rectpack、toolz、networkx、
  natsort、watchdog、qrcode、**kfactory(純 python,包 klayout pymod)**…
- C/C++/Rust(兩平台 cp312 wheel 覆蓋全查 ✓,PyPI JSON):numpy、scipy、pandas、
  matplotlib、scikit-image、shapely、orjson、pydantic-core、pygit2、freetype-py、
  mapbox_earcut、klayout(= 既有 external wheel)、trimesh(pure)…
- **「純 python 到哪」的精確答案**:第一個非純 python 依賴 = numpy(C;core 已有
  源建先例,**不卡**);第一個**源建必卡**的,按撞牆順序:
  1. **orjson / pydantic-core = Rust 工具鏈**(sdist 需 Rust + maturin;離線契約無 Rust vendor)
  2. **scipy = 外部 BLAS/LAPACK**(meson 硬要求;core 未 vendor openblas)
  3. **shapely = GEOS**(sdist 不捆;需系統 libgeos)
  4. **pygit2 = libgit2**
  - v1 猜測的 rtree(libspatialindex)/GDAL **不在依賴宣告中** — 猜測關閉。
- wheel 覆蓋實查(2026-12-13):scipy 1.18.1 / shapely 2.2.0 / pydantic-core 2.50.5 /
  orjson 3.13.0 / pygit2 1.21.0 / pandas 3.1.2 / matplotlib 3.11.2 / scikit-image 0.26.0 /
  klayout 0.30.14 / lxml 6.2.1 — manylinux aarch64 + macosx arm64 全有 ✓。
- **v1 的「先試 core(pypkgs)」可以關閉**:不必試 — sdist 模子必撞 1–4(四個系統級/
  工具鏈級依賴)。判定改為「**直接 wheel external 模子(klayout 先例),等需求觸發**」。
- ⚠ 版本註記:依賴取自 main(10.0.0rc1,RC);stable 9.x 依賴可能略異,觸發時以
  pin 版重查(§10)。

### 3.5 klayout CLI 兩條路(B5)

ORFS 對 CLI 的實際需求(vendored Makefile 實查):DRC/LVS deck =
`klayout.sh -zz / -b -rd in_gds=… -rd report_file=… -r <deck.lydrc/.lylvs>`;
def→GDS(`def2stream.py`)走 pymod,**B3 shim 已覆蓋**。差的就是「deck 本尊」這一刀。

| | 路 A:官方 binary | 路 B:源建 `-without-qt` |
|---|---|---|
| 取得 | klayout.de 下載頁(dmg / RPM / DEB)| external repo 存源(**371 MB**,GitHub API 實查同 external-repos.md §3b)+ 建置腳本 |
| 平台覆蓋 | Linux **僅 x86_64**(Rocky9 / Ubuntu18 等)**— 無 linux-aarch64**;macOS arm64 ✓ 但 dmg 標籤綁最新 macOS(26.1 / 27.2),舊版相容未驗 | 兩平台皆可;Qt 完全可關;`-python <stage python>` 用本 suite 的 CPython,`-noruby` 可關 |
| 兩平台契約(鐵則 4)| **破功一半**:linux arm64 必缺 → Linux 端無論如何得源建 | ✓ 單一路徑覆蓋兩平台 |
| 授權 | GPL-3.0-or-later(PyPI `license` / GitHub SPDX 實查)| 同源同授權 |
| 功能面 | 完整(GUI + batch)| 核心庫 + pymod;無 GUI/viewer(`-without-qt` implies `-without-qtbinding`);**`-b -rd -r deck` 對 .lydrc/.lylvs 的支援需實測(未驗)** |
| 體積 | binary 未驗(估 60–90 MB/平台;wheel 20–28 MB 可參考)| external repo 91 → ~460 MB(源進來);core **0 增** |
| 建置時間 | 0(下載)| **未驗**(初估 0.5–2 h/平台;v1「2–4 h」憑記憶)|
| 風險 | 平台缺口 + 版本/OS 綁官方發佈節奏 | 建置時間成本;deck 相容未驗;`-zz`/`-b` 旗標面需對照 ORFS 呼叫形 |

旗標實查:klayout `build.sh` @ master(2026-12-13)—
`-without-qt`:「Qt-less build of the core libraries (including pymod)」(implies
`-without-qtbinding`);`-python <prog>` / `-nopython`、`-ruby <prog>` / `-noruby`。

**判定:路 B 為主案** — 單一路徑、兩平台契約成立、且「源建」正是離線契約本意;
併入**現有** klayout external repo(同上游/同授權/同節奏 → 不開新 repo,repo 內分
`wheels/` + `src/`,partial clone 可只取 wheels/)。替代案見 §5 #5。

## 4. external repo 命名與切分粒度(v1 缺,新節)

**命名**(家族 = `eda-cad-builder-*`):

- 新 repo 一律帶 kind 前綴:`pdk-`(資料)、`toolchain-`(重型工具)、
  `bin-`(預建二進位;若有新例)。name 用上游慣用小寫(nangate45 / asap7 / riscv)。
- 既有 `eda-cad-builder-klayout`(無前綴)**不改名**:EXTERNAL.txt pin 是單一真相,
  名稱只是標籤;rename 的破壞(clone 重指、文件連結)> 收益。
- 單一快照歷史(上游更新 = squash 一 commit;舊版 pin 舊 commit)照 external-repos.md §2。

**切分粒度**(一 PDK 一 repo vs 多 PDK 一 repo)判準 = **「上游 + 節奏 + 授權 + 消費者」
四同 → 合;一異 → 拆**,拆的單位 = **PDK 家族**(同一 foundry / 同一 open_pdks 契約):

| 案例 | 決策 | 為什麼 |
|---|---|---|
| sky130A(hd/hs/ram/io…)| 已併單一 `pdk-sky130` ✓ | 同上游(volare)、同節奏、同授權、同一批消費者 — 「家族」正例 |
| nangate45 | 若 external 化 → 獨立 `pdk-nangate45` | 上游 = ORFS 樹(節奏隨 ORFS release)、與 sky130 無家族關係 |
| asap7 完整版 | 預留 `pdk-asap7` | 同上,獨立上游樹 |
| gf180mcu / IHP SG13G2(未來)| 各自獨立 | 即便與 sky130 同屬 volare 家族,**pin 節奏各自獨立** → 不合併;「同上游」不足以合,合併會讓 sky130 升級動到 gf180 的 pin(sparse 取用也變粗)|
| klayout wheels + 源 | 併現有 repo 分目錄(§3.5 判定)| 同上游、同授權、同節奏 — 非資料類的「合」例 |
| toolchain-riscv vs toolchain-arm(§5)| 各自獨立 | 上游樹不同、需求時點不同 |

體積**不是**拆/合的主因:分片(< 90 MB/片)+ sparse/partial clone 已解取用粗細;
主因只有節奏、授權、上游三者。消費者數量是結果(builder/<consumer>.sh 一對一),
不是原因。

## 5. 逐項決策(每項:主案 / 替代案 / 觸發 / 退場)

| # | 項目 | 主案 | 替代案(何時改用)| 觸發條件 | 退場條件(主案作廢)|
|---|---|---|---|---|---|
| 1 | **cocotb 2.0.1 + pytest 8**(E4)| 鑑別後升 core pypkgs(pytest 純 python 幾 MB;cocotb 2 sdist 原地編譯同 1.9 模子)| harness 相容層:鑑別後差異屬「benchmark 端依賴 2.0 行為」且 core 升級成本不成比例 | CVDP 公開題轉錄開跑(AB2)| CVDP 題在 core 現行 1.9.2 全綠 → 不升級、不並存(variants 腳手架即拆)|
| 2 | **LibreLane(librelane)** | core:python 包 whitelist(slim 複製,估 10–20 MB,**未驗**)+ 依賴分類 — 純 python 走 pypkgs、psutil/rapidfuzz sdist 源建(先例)、lxml 走 wheel external、klayout 用既有 wheel 0.30.14 ✓ | 整包 wheel external(klayout 模子):whitelist 盤點 > 30 MB,或 lxml 源建意外成線 | TicTac 轉錄開工;先做 whitelist 盤點(§10)| 上游改吃 ciel 抓 PDK 且導不到本地 mirror → 離線契約不合,整包降級 external 也不解時,縮需求(只轉錄其非 PDK 題)|
| 3 | **Nangate45** | core:ORFS whitelist 加 `flow/platforms/nangate45`(全套 10 MB,§3.2),`builder/orfs.sh` 佈到 `share/orfs/flow/platforms/` | `pdk-nangate45` external(名字已預留;若其他 ORFS-family platform 也要進) | PDAgent 開放版(或 Flux 系)轉錄時 | 需求長到完整版圖集/multi-corner(> 50 MB),或 `share/orfs` 膨脹 > 15% 樹快照 |
| 4 | **gdsfactory** | external wheel 倉(klayout 模子;**v1 的「先試 core」查證後否決** — sdist 必撞 Rust/BLAS/GEOS/libgit2,§3.4)| (a) core sdist — 已否決;(b) 不支援:AnalogLayoutWorld 不轉錄,題目只取其產物格式 | AnalogLayoutWorld 類題目真的要跑(repo 現未開源,急迫性低);觸發時才盤點 wheel 清單體積(估 300–600 MB,未驗)| 上游 stable 9.x 依賴若與 §3.4 實查大幅不同,重查後再定;需求消失 = 永不觸發 |
| 5 | **klayout CLI(B5)** | **源建 `-without-qt`**,併入現有 klayout external repo 分 `src/`(§3.5)| (a) 官方 binary 補 darwin 端(建置時間省;但 linux arm64 仍缺 → 只能是補充不是主案);(b) **pymod 轉譯 deck**:把 ORFS `.lydrc/.lylvs` 需求翻成 klayout.db python 腳本(def2stream shim 先例)零建置成本 — 代價是失去「官方 deck 本尊」的對照性 | B5 開工(todo 動線 E1 之後)| `-b -rd -r` 實測跑不了 ORFS deck → 改 (b) pymod 轉譯,需求縮到「def2stream 已有」 |
| 6 | **RISC-V GCC cross(D3)** | external `toolchain-riscv`(external-repos.md §4.3 模子不變:存來源 + 建置腳本)| R1 binutils 進 core(D2 先行,來源 ~25 MB)再說 | 有 C 程式需求(Phase 9 後段;coremark / riscv-tests)| R0/R1 已滿足 benchmark 需求 → R2 永不開(external-repos.md §4.0 分級本意)|
| 7 | **benchmark 題目資料** | core 收轉錄後 `tools/agentbench/taskpack/<bench>/`(轉錄包數 MB、可驗 hash);原始集(HF/GB 級)fetcher 按需抓,不進 git | 無 | E1 harness 骨架起,隨 AB1/AB2 逐 bench 增 | 單一 bench 轉錄包 > 100 MB(幾乎不可能)才考慮 external |
| 8 | **FakeRAM / PicoRV32 等轉錄 DUT** | core fixture(`tests/` 或 taskpack 內),小 RTL/模型隨題走 | — | 各 bench 轉錄時隨題走 | — |
| 9 | **私有題 / reference** | **哪裡都不進**(不做清單)| — | 永不 | 永不 |

## 6. 樹快照勾稽(量化,基準 = 317 MiB,§3.1)

| 方案 | core 樹快照增量 | external 家族增量(現 391 + 91 = 482 MB)| 備註 |
|---|---|---|---|
| +Nangate45 進 core | +10 MB 來源 → packed 估 +3–10 MB(LEF/lib 高壓比、GDS 低)→ **≈ 320–327 MiB(+1–3%)**| 0 | 主案 #3 |
| +librelane whitelist 進 core | +10–20 MB(**未驗**)→ +3–6% | +lxml 等 wheel 估 20–40 MB | 主案 #2 |
| +gdsfactory(core sdist)| **否決** — 不只體積,是 Rust/BLAS/GEOS/libgit2 四個建置依賴 | — | §3.4 |
| +gdsfactory(external wheel)| 0 | 估 +300–600 MB(**未驗**)| 主案 #4 |
| klayout CLI 源建 | 0 | 91 → ~460 MB(源 371 MB) | 主案 #5;partial clone 可只取 `wheels/` |
| klayout CLI 官方 binary | 0 | +60–180 MB(**未驗**,且 linux arm64 缺件)| 替代案 |
| RISC-V GCC external | 0 | +來源 ~180 MB;產物數百 MB–1 GB(external repo 不裝產物,離線建)| external-repos.md §4.1 已實測 |
| taskpack 進 core | 每 bench +1–10 MB | 原始集不進 | 主案 #7 |

判讀:全部主案疊加,樹快照 317 → ≤ ~340 MiB(**+7% 內**);external 家族的成長由
分片 + partial clone/sparse 吸收。這就是「100 MB 門檻 + 資料本質判準」的量化意義。

## 7. 新項目出現時的決策流程(五問,v2 修訂)

1. **能從源離線重建嗎?** python 套件再加一問:源建只靠 host cc + 已 vendor 庫嗎?
   (撞 Rust/BLAS/GEOS/libgit2 級 → external wheel;有 C 不答案)
2. **本質是資料還是工具?**(資料 → 依體積分流;小資料 fixture 進 core)
3. **體積多大?**(源 > 100 MB 或產物巨大 → external;量法照 repo-layout.md,
   樹快照口徑,別用歷史 closure 量法)
4. **授權與更新節奏跟工具鏈同步嗎?**(獨立主體/節奏 → external)
5. **單一消費者還是多家共用?多家共用且獨立演進 → external**;PDK 類另套 §4 粒度判準。

任一問答到 external → 走既有契約:`vendor/EXTERNAL.txt` pin + manifest.sha256 +
fetch-external.sh + builder die 帶指引 + audit 獨立驗;**單一快照歷史**;
新 repo 帶 kind 前綴(§4)。

## 8. 守則(重申 + v2 新增)

- 單一 streamlined 工具鏈;多版本並存只是鑑別差異的暫時腳手架,消解即拆;
  不為單一 benchmark 改 core pin。
- > 100 MB 或預建二進位一律 external;資料類以本質為主判準,體積為輔。
- **python 套件進 core pypkgs 的條件(v2 新)**:sdist 源建只靠 host cc + 已 vendor 庫
  (numpy/cocotb 先例);需要 Rust / 外部數學庫 / 系統 C 庫 → wheel external,
  **不為單一套件開新的 vendor 庫線**。
- EDA 工具不需要 GCC cross;軟體工具(RISC-V)由小到大分級(R0 core → R1 binutils
  core 候選 → R2 GCC external optional)。
- 不把 benchmark 私有題/reference 解放進 repo;不自創題充數;harness 不觸網。
- **external 命名與粒度(v2 新)**:新 repo 帶 kind 前綴;PDK 家族四同才合、一異即拆;
  既有 repo 不改名。

## 9. 執行順序與驗收(對齊 todo.md 動線 D1 → E1 → E4 → B5)

驗收格式 = AGENTS.md 驗收標準:verify 全綠(現 88 項)+ regression 兩平台 0 FAIL
(對 baseline suite diff)+ audit-offline 通過;新坑當場進 pitfalls。

| 序 | 事 | 改動面 | 驗收判準(增量)|
|---|---|---|---|
| 1 | **D1** R0 組譯器進 core(本計畫 #6 的 core 半)| 純新增 python + fixture(無新來源、無 external)| verify +1(RV32E asm 程式在 SERV/Ibex iverilog 上執行)= 78;regression 新增/沿用 e2e/serv-* 變體,兩平台 0 FAIL;audit 不變;README/AGENTS「N 項」同步 |
| 2 | **E1** harness 骨架(本計畫 #7 契約先行)| `tools/agentbench/`(`run/verify/report`、taskpack/、profiles.d/、results/ gitignored)| 轉錄樣本(VerilogEval 公開題子集)兩次 run 零差;audit 語意:harness 內無觸網路徑;verify 主計數不變(harness gate 手動挑)|
| 3 | **E4** cocotb 2 + pytest 鑑別(本計畫 #1)| variants(`share/variants/`)— 不進 verify 主計數 | 差異清單(agent-benchmarks §3.3)每筆有歸類;消解方向定案:升 core → pypkgs + pytest/cocotb2,verify 計數更新 + 兩平台全綠;消解不了 → harness 相容層 + 理由入檔 |
| 4 | **B5** klayout CLI(本計畫 #5)| external klayout repo(+`src/`)+ `builder/klayout.sh` + core 無源變動 | 開工第一件事 = §10 未驗項實測(without-Qt 建置時間、`-b -rd -r` deck 相容);verify +1(`klayout -b -r` 煙囪 deck;mirror 缺 = SKIP 帶理由)= 79;ORFS `6_drc.lyrdb` 目標真跑一發(sky130hd/gcd);regression e2e/orfs-* 加 klayout DRC 變體;audit 對 external 獨立驗;兩平台 |
| 5 | Nangate45 / librelane / gdsfactory | 各自觸發條件到了才動(§5 表)| 各自表列 + 樹快照重測(§6 對照)+ `tools/baseline.sh local` 一鍵(suite diff 對照 commit 版 baseline)|

每步通用:兩平台 green(darwin arm64 native + linux arm64 docker 斷網);
`docs/pitfalls.md` 新坑當場寫;文件落點照 §0 分工,不在本計畫累積狀態。

## 10. 未驗清單(需實測/盤點;動工前先補)

| 項 | 未驗內容 | 何時補 |
|---|---|---|
| Nangate45 | 10 MB 引自 external-repos.md §5(26Q4 tarball 量測),本地 whitelist 樹無 platforms 未重測;platform 內最大單檔未列 | #3 觸發時 fetch ORFS 全量一次實測 |
| librelane | whitelist 後實際體積;PDK discovery(ciel)離線導接;KLayout 步驟用 pymod 或 CLI | #2 觸發(TicTac 轉錄)盤點 |
| gdsfactory | wheel 全清單總體積(估 300–600 MB);最小可跑子集;stable 9.x 依賴與 main 的差異 | #4 觸發時以 pin 版重查 |
| klayout CLI 源建 | 建置時間(估 0.5–2 h/平台);without-Qt 對 `-b -rd -r deck(.lydrc/.lylvs)` 的支援;對 ruby-macro(`flow/scripts/klayout/*.rb`)的取捨 | **B5 開工第一件事** |
| klayout 官方 binary | 各平台 binary 實際體積(估 60–90 MB);arm64 dmg 對較舊 macOS 的相容 | 僅替代案 (a) 啟動時 |
| 樹快照增量 | §6 的 packed 增量均為估算(來源 MB ≠ pack MB),落地後以 pitfalls.md 量法重測回填 | 每項落地後 |

## 11. 併回計畫(本文件退役條件)

- **每項落地即併回**:契約/pin/builder 動線 → external-repos.md(§0 現況表加行、
  §3b/§5 加段;如 klayout CLI 落地後,其 §3b 的「✗ 沒有 CLI」缺口改 ✓);需求結論 →
  agent-benchmarks.md §2(差距矩陣結論欄更新);待辦 → todo.md;本計畫 §5 該行縮成
  「已落地,見 external-repos.md §x」。
- **判準類內容退役時一次搬**:§2 判準表 + §4 命名粒度 + §7 五問 → external-repos.md
  §1(切分規則節擴充),該節成為單一真相;§6 勾稽數字 → repo-layout.md 重測時引用。
- 全項落地(或明確否決)後:本文件刪除或縮為 stub(一行指向 external-repos.md §1);
  v1 同步刪。判準的後續修訂直接改 external-repos.md,不再開 v3。

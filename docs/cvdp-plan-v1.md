# CVDP 轉錄計畫(v1)— VerilogEval 的替代與 E4 前置

> 2026-12-13 初稿。**決策:VerilogEval 放棄**(題型 = 太簡單的 code completion;
> CVDP 是同一 NVlabs 的直系後繼,2025 公開後已是開源 SV agent benchmark 的事實
> 標準)。本計畫回答:(1) 為什麼是 CVDP、備選為何不選;(2) E4(cocotb 2.0.1 +
> pytest 8.3.2)的落地形態;(3) 轉錄管線與選題;(4) 分數重現。
>
> 上位文件:[agent-benchmarks.md](agent-benchmarks.md) §1.1(CVDP 查證)、§3.3
> (variants 守則)、§5(AB1/AB2 分階)、[../tools/agentbench/README.md]
> (../tools/agentbench/README.md)(harness 契約)、[todo.md](todo.md)(E2/E4)。

## 0. 心智模型(一句話)

> 題目資料 = 網路機抓 → 鐵則 3 產生器 → committed taskpack;**執行與評分完全離
> 線**。cocotb 2 只以 variant 腳手架進場,鑑別消解後拆(§3.3:多版本並存只是暫時
> 工具,單一 streamlined 工具鏈不變)。

## 1. 為什麼是 CVDP(決策紀錄 + 備選對照)

| 備選 | 判決 | 理由 |
|---|---|---|
| VerilogEval | **放棄** | 題型太簡單(組合/時序小 module completion);CVDP 是其直系後繼 |
| **CVDP** | **主線** | 783 題 / 13 類 + heavy agentic 集;雙授權(非代碼 CC BY 4.0 / 代碼 Apache-2.0,2026-12-13 LICENSE 實查更正);HF 公開;pin 恰好貼我們的 stack(見 §2);分數可與公開榜對照 |
| CLOSER-Bench | 格式標竿,不轉錄 | **repo 未公開**(僅 arXiv)— 沒得轉;其預算分級 + G 閘格式由 AB3 自建 sky130 任務包沿用 |
| VeriScope | 後備 | NeurIPS 2026、568 題公開;但 40% 權重是 LLM 評審(永在離線圍外),只收 60% 功能面 |
| PDAgent-Bench | 低優先 | 公開但主榜 = 單輪問答/腳本,非 agentic;全流程部分靠 PlaceReasoner/analog suite |
| Analog Design Bench | 後段 | HF 公開、ngspice+SKY130 近可跑;等前端線收口 |

## 2. 已查證事實(agent-benchmarks.md §1.1)

- 規模:783 題 / 13 類(生成、驗證、除錯、重用、規格對齊…);另有 heavy agentic
  集(真 repo 以 git bundle 交付,agentic 在 docker 內動檔案)。
- 評分:Pass@1(多重取樣)、Pass@k;理解題用 BLEU/ROUGE + LLM 評分。
- 工具鏈 pin:**Icarus v13_0(= 我們的 pin)、Verilator v5.038(我們 5.x)、
  Yosys 0.40(我們 v0.71 更新)、cocotb 2.0.1、pytest 8.3.2**;商業題需 Xcelium。
- 授權/來源:**雙授權(2026-12-13 LICENSE 實查)** — dataset 非代碼 = CC BY 4.0、
  dataset 代碼(TB/harness)= Apache-2.0、第三方題材 NOTICE 逐組件歸因;HF
  `nvidia/cvdp-benchmark-dataset`(reference 不公開);repo `NVlabs/cvdp_benchmark`;
  arXiv 2506.14074。

### 2.1 HF dataset 實查(2026-12-13;§7 前三項未知全部解消)

- **檔案面**:版本化 jsonl(v1.1.0 最新)× 六 configs = nonagentic / agentic /
  agentic_heavy × commercial / no_commercial(comprehension 已註解掉);
  `no_commercial` = 非 Xcelium 面 = 我們的轉錄對象。另有
  `cvdp_v1.1.0_agentic_heavy_…_public/` 目錄(heavy 集)。
- **nonagentic_code_generation_no_commercial = 302 題**(5 cid × easy/medium:
  cid002 48/46、cid003 41/37、cid004 30/25、cid007 22/18、cid016 21/14)。
- **schema**:每題 = `id` + `categories` + `harness.files` + `input{context,prompt}`
  + `output`(response 與 reference 檔 = **空字串,官方就抽掉** — 評分本來就不
  靠 reference 對比)。`harness.files` = docker-compose.yml(`__OSS_SIM_IMAGE__`
  佔位)+ `.env`(SIM=icarus、VERILOG_SOURCES、TOPLEVEL、MODULE)+ `test_runner.py`
  (**`from cocotb_tools.runner import get_runner` = 2.0 官方 runner**)+
  **cocotb python TB(題題自帶)+ harness_library.py**;cid016 等另有 synth.py /
  lint.py(綜合 / lint 題型 harness)。
- **評分 = cocotb TB pass/fail(results.xml)**,機判、無 LLM 評審 — 302 題
  **全部可離線機判**(§7「可機判比例未知」解消:nonagentic 面 = 100%)。
- **context 分布**:169 題純 prompt(自含規格)、133 題帶 1 個待修/擴充的 `.sv`。
- **cocotb 2 = CVDP 硬需求(實證)**:221/302 TB 用 `Timer(…, unit=)`(2.0 改名,
  docstring 明載 renamed from `units`);cocotb 1.9.2 對 `unit=` = TypeError。
  **零題**用 1.9 的 `units=`。

## 2.5 其他 Agent IC 設計 benchmark 的接續路線(計畫覆蓋面)

本計畫的轉錄主線 = CVDP,但 harness(taskpack 契約 + verifier 插件制)是
**benchmark-agnostic** — 每個新 benchmark = 新 taskpack 目錄 + 新 verifier 檔,
不改 harness 本體。各家的接續與前置:

| benchmark | 接續 | 前置 | 預定階段 |
|---|---|---|---|
| **CVDP** | 本計畫主線 | E4(cocotb 2 + pytest) | AB1b/AB2 |
| **CLOSER-Bench** | **repo 未公開** → 只當格式標竿;自建 sky130 任務包(ORFS 設計 + 注入時序違規,預算分級 + G 閘) | ORFS sky130hd ✅、Magic/netgen ✅ | AB3 |
| **PDAgent-Bench 主榜** | **不做** — 主榜是單輪問答/腳本(非 agentic),且 vendor 題(Innovus/ICC2)在離線圍外 | — | — |
| PlaceReasoner(PDAgent 的 agentic 部分) | 轉錄候選 | Nangate45(先 core 10MB 子集,split-plan #3) | AB3 後 |
| PDAgent analog layout suite(22 顆 SKY130 電路) | 轉錄候選 | B5 klayout CLI、netgen ✅、ngspice+SKY130 models ✅ | B5 之後 |
| **VeriScope** | 部分轉錄 — 60% 功能面可離線;40% LLM 評審永在圍外 | 同 CVDP 管線 | AB1b 之後 |
| **TicTacBench** | 僅匿名 repo → 轉錄受限,候選 | LibreLane(split-plan #2)、sby ✅ | LibreLane 落地後 |
| **Analog Design Bench** | 轉錄候選(HF 公開) | ngspice + SKY130 models ✅、隔離 verifier | AB4 |
| **ICLayout-Bench** | 92 公開題可轉錄 | 開源 PDK 子集(sky130/gf180)、klayout CLI? | 後段 |
| **AnalogLayoutWorld** | 暫緩 — **repo 未開源**;開源後接 | gdsfactory(wheel-external)、B5 | 開源後 |

與二手摘要的出入(查證更正,詳 agent-benchmarks.md §1.4):PDAgent-Bench 現為
**343 題**且主榜**非 agentic**(無「10 個全流程專案 TinyRISCV/AES-256」);ICLayout-Bench
是 **165 題 / 13 PDK**(92 公開),不是「92 題 / 4 PDK」;CLOSER-Bench 與
AnalogLayoutWorld 的 **repo 都尚未公開** —「能轉錄」與「想轉錄」要分開。

SERV 的定位(與摘要一致):SERV 不是 benchmark,是本 repo 的**工具鏈載體**
(真設計基線);在 CLOSER 格式的自建任務裡它可以當被測 DUT,兩個角色不衝突。

## 3. E4:cocotb 2.0.1 + pytest 8.3.2 的落地形態

- **variants 並存(§3.3)**:cocotb 2.0.1 + pytest 8.3.2 side-install 到 stage 獨立
  目錄(如 `share/python-variants/cocotb2/`),以 `PYTHONPATH` 前綴切換;**不動 core
  pin(cocotb 1.9.2)**。既有 cocotb gates 全走 1.9.2,行為零變。
- **vendor 面**:cocotb 2.0.1 + pytest 8.3.2(+ pytest 依賴 iniconfig/pluggy/
  packaging 等,先盤點)進 `tools/vendor.sh` + MANIFEST;安裝寫新 builder 腳本或
  pypkgs.sh 加段(variant 目錄不進 pack 主體,作為鑑別腳手架)。
- **鑑別測試**:既有 cocotb fixtures(verify 的 counter 1..5、SERV cocotb gate)
  在兩版本下各跑一遍,差異逐筆歸類(工具能力 / 題目側 / 我們的包裝)— 同 E3 方法。
- **消解決策點**:CVDP 轉錄若證明 2.0.1 為必要(pytest runner 形態、API 面)→
  「升 core pin」例外條件成立(§3.3 守則「不為單一 benchmark 改 core pin」的例外 =
  benchmark 本身是主線目標,即本計畫);否則 variant 留在 harness 層。
- **已知風險**:cocotb 2 的 runner 重寫(pytest 整合)與 iverilog VPI 註冊面變化 —
  先用一支最小 fixture 在 2.0.1 + iverilog 下驗通再展開。

**E4a 落地紀錄(2026-12-13 晚)**:組件 `cocotb2-variant`(unit B)→
`_variants/cocotb2/`(gitignored,不進 stage/pack)。裝法 = 無 pip:
`setuptools.build_meta`/`flit_core.buildapi` 直接建 wheel → zipfile 解壓
(builder/cocotb2-variant.sh;backend 依 pyproject 分派,hatchling 不接)。
裝序 = flit_core → packaging → setuptools_scm → iniconfig → pluggy → pytest
→ cocotb2(PYTHONPATH 前綴讓每步看見已裝伙伴)。踩雷與修法 = pitfalls「E4a」兩列
(setuptools 複製式安裝丟 entry_points.txt;scm 版本機制 + PEP 639 classifier)。
**E4b 鑑別筆記**(fixture tests/cocotb2_variant/;2026-12-13 完整鑑別):

| # | 差異 | 面向 | 歸類 |
|---|---|---|---|
| 1 | runner 搬家:`cocotb.runner` → **`cocotb_tools.runner`**(套件拆分)| runner import | 工具能力 |
| 2 | runner API 改名:`sim_build` → **`build_dir`** + 新增 `test_dir`(results.xml 落 test_dir)| runner API | 工具能力 |
| 3 | env 改名:`MODULE` → **`COCOTB_TEST_MODULES`**、`TOPLEVEL` → **`COCOTB_TOPLEVEL`**;**舊名 = 硬錯誤**(`RuntimeError: COCOTB_TEST_MODULES … not defined`),非無聲忽略;`TOPLEVEL_LANG` **不變** | 啟動契約 | 工具能力 |
| 4 | 直譯器發現:**`PYGPI_PYTHON_BIN`**(新,必要)+ **`LIBPYTHON_LOC`(仍必要)** — runner 經 find_libpython 自動補,手動 vvp 流要自帶;缺任一 = bootstrap `dlopen("")` 炸(utils_dyn_open 空名)| 啟動契約 | 工具能力 |
| 5 | **1.9 時代 TB 原碼零改寫相容**:counter(count_five)與 SERV(serv_add_sw,x3=12 @ cycle 141)兩真 fixture 於 2.0.1 全綠 — `@cocotb.test()`/`Clock`/`start_soon`/`Timer(units=)`/`BinaryValue.binstr` X-safe 技巧/`COCOTB_RESOLVE_X` 全不變 | TB API 面 | **題目側 = 零改寫** |
| 6 | VPI 載入面不變:`vvp -M <libs> -m libcocotbvpi_icarus` 同 1.9;`.vpl` 副檔名兩版同名(非差異 — 初判「.so→.vpl」已排除)| sim 載入 | 無差異 |
| 7 | 上游品質訊號:env 錯誤路徑有內部 bug(`RegressionManager` 無 `_running_test` → AttributeError 蓋掉原訊息);正常路徑不受影響 | 上游觀察 | 記錄 |

**對手動流的結論**:cocotb 2.0.1 的經典 `iverilog → vvp -M … -m` 流**仍在**,只是
env 契約換新(#3/#4)— 手動流契約 = `PYGPI_PYTHON_BIN` + `LIBPYTHON_LOC` +
`COCOTB_TEST_MODULES`/`COCOTB_TOPLEVEL` + `TOPLEVEL_LANG` + `PYTHONPATH` 前綴
variant。runner 為官方路(2.0 移除 Makefile flow)。

**Pin 決策(2026-12-13 實查後定案方向;AB2 樣本跑通 = 執行驗證)**:CVDP 題目
TB **本身就 require cocotb 2** — 221/302 用 `unit=`(§2.1),cocotb 1.9.2 對
`unit=` = TypeError → 2.0-only API 已現形,「例外條件」成立(benchmark 本體 =
本計畫主線)。消解形 = **CVDP 評測面走 variant(cocotb2 verifier),core pin
1.9.2 不動**:既有 cocotb gates 零變、評測與工具鏈各用各的 pin、單一
streamlined 工具鏈不受 variant 汙染(variant 不進 stage/pack)。harness 的
cocotb2 verifier 走 runner 形態(官方路;CVDP 自帶的 test_runner.py 同款)。

## 4. 轉錄管線(鐵則 3)

- **產生器**:`tools/make_cvdp_taskpack.sh`(比照 `make_asap7_pnr_fixture.sh`:
  網路機抓 → trim → 成品 commit;來源快取 `vendor/src/cvdp-fixture/`)。
  HF 抓取用 `huggingface_hub snapshot_download`(網路機需求,離線端零觸網)。
- **選題策略 v1**:分層樣本先行 — 每類 1–2 題、只收非 Xcelium、可機判的功能題
  (~15–30 題)驗整條管線;管線綠後全量(783 中可離線機判者)。
- **taskpack 對應**:CVDP 題 → `tools/agentbench/taskpack/cvdp/<id>/`:
  `task.yaml`(verifier:`sim-iverilog` 或新 `cocotb2` verifier;private = CVDP
  testbench/reference;public = 題目 statement)、`hidden[]` 記 private 輸入清單
  (污染檢查用)。
- **不做**:Xcelium 商業題;LLM-judge 權重題(BLEU/ROUGE 機械可算,但評分口徑與
  官方不一致 → 不收理解題,只收功能可判題);私有題/reference 永不進 repo。
- **pass@k 與取樣**:harness 對同一 solution 的評分是確定的;多重取樣屬 agent 端
  eval loop(叫 N 次 agent、各存一個 run 目錄),harness 只負責逐 run 判 PASS/FAIL
  與 `report` 聚合 — 口徑寫進 agentbench README,避免「harness 內做取樣」的污染。

**轉錄管線落地紀錄(2026-12-13 深夜;§6 序 3 完成)**:
- 產生器 = `tools/make_cvdp_taskpack.sh`(skip-existing 抓 v1.1.0 jsonl →
  `vendor/src/cvdp-fixture/` 快取(audit 對 `*-fixture` 免 MANIFEST)→
  **決定性選題**(桶內按 id 排序取前 N)→ 轉錄 committed taskpack;每題
  `NOTICE.md` 帶 CC BY 4.0 / Apache-2.0 歸因)。
- **AB2 種子 = 16 題**(8 桶 × 2:cid002/003/004/016 × easy/medium;cid007
  = 40 題 synth/lint 題型,v1 過濾不收、另立 verifier 再收);reference 全空
  = 汙染檢查零命中;pack 83 檔 508K。
- **verifier = `tools/agentbench/verifiers/cocotb2.sh`**(cocotb 2.0.1 variant ×
  icarus runner;results.xml 機判;TB 吃 plusargs 時 = 官方同款 sweep ×10、
  向量序列 seed 固定)。兩支鑑別筆記進 verifier 檔頭註解:runner 會以 driver
  的 `sys.path` **覆寫** sim 子程序 PYTHONPATH(TB 目錄必須先進 sys.path);
  **cocotb 2.0 的 XUnit 不寫 testsuite 屬性**(1.9 有 tests/failures/errors)
  → 判準 = 數 `<testcase>` 與 `<failure>/<error>` 子元素。
- **管線驗證**:手寫 good solution ×2 題 — penc(plusargs sweep)good→PASS /
  bad→FAIL / **兩次 run 零差**(result.json 僅 wall/ts 異);16qam(自含 TB +
  `params: N=4`)功能等價 model → PASS(100 測例 0.22s)。兩條 verifier 路徑
  (sweep / 單跑)全綠。

## 5. 分數重現與 baseline(AB2 驗收)

- 兩次 run 零差 = 重現;差異逐筆歸類(工具能力/題目側/包裝)。
- baseline 分數檔(逐題 PASS/FAIL + 題數 + toolchain sha)落 `docs/`,與
  regression baseline 同規則:改動後重跑對照,PASS→FAIL 一律視為迴歸。

## 6. 執行順序

| 序 | 事 | 產出 |
|---|---|---|
| 1 | E4a:vendor cocotb 2.0.1 + pytest 8.3.2(+依賴盤點)→ variant side-install | stage 可切換兩版本 |
| 2 | ~~E4b:既有 fixtures × 兩版本鑑別~~ ✅ 2026-12-13:counter + SERV 兩真 fixture × 2.0.1 全綠,差異清單 7 筆逐筆歸類(§3)| 差異清單 + pin 決策輸入 |
| 3 | ~~轉錄樣本~~ ✅ 2026-12-13:16 題分層樣本(§4 落地紀錄)+ cocotb2 verifier + good/bad 管線驗證綠 | taskpack/cvdp/ 16 題(AB2 種子)|
| 4 | E4 消解決策(pin 升級 vs harness 層留用) | 決策紀錄進 sv-frontend 式文件或本檔 |
| 5 | 全量轉錄 + 兩次 run 零差 + baseline 分數檔 | AB2 驗收達成 |
| 6 | (後段)heavy agentic 集(git bundle、docker 內動檔) | 另立計畫 |

## 7. v1 已知不足(給 v2;2026-12-13 實查後更新)

已解消(§2.1 / §3 鑑別 / E4a):HF dataset 格式 ✅、cocotb 2 API 面(`unit=`)✅、
pytest 依賴樹 ✅、nonagentic 面可機判比例(100%)✅、cocotb 2.0.1 × iverilog
VPI(counter + SERV 全綠)✅。

仍未查:

- agentic / agentic_heavy 面的交付形(git bundle 真 repo)與轉錄管線適配。
- LICENSE 的 NOTICE 逐組件歸因細節(轉錄題的歸因行 = 產生器職責,寫進 taskpack)。
- commercial 面(302 對應的 Xcelium 題)與 no_commercial 的題數對應關係
  (783 = 全 config 合計?未逐檔清點)。
- CVDP TB 用到的其餘 2.0-only 面(除 `unit=` 外:如 `random` seeding 契約、
  results.xml 解析細節)隨 AB2 樣本逐題驗。
- 磁碟:主碟剩 ~43GB;HF 快取(v1.1.0 六 jsonl ≈ 20MB)與 vendor 樹空間預算未列。

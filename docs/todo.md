# TODO 清單

> 按「一件事一個勾」拆;完成即刪列並在 commit 說明。路線圖總覽見 README,
> benchmark 面的差異清單見 [agent-benchmarks.md](agent-benchmarks.md) §3.3。

## 下個 session 起點(2026-12-13 squash 後)

**已收口**:yosys v0.71 升級(內建 sv-elab,Ibex 可綜合)+ C 段 Linux 收口 + B 段消費端
接線(ORFS + sky130 + KLayout;ORFS sky130hd/gcd e2e 全綠 + Magic DRC 0 + netgen LVS
match)+ **A6 Ibex 進 OpenROAD(sky130hd e2e + Magic DRC 0;regression
`e2e/orfs-ibex(-drc)`)**,兩平台斷網全綠(verify darwin 83、linux 全測
66/0/0 @ `0f27cf090`、audit;詳 [sv-frontend.md](sv-frontend.md) 與
tests/orfs/README.md)。
**建議動線**:D1(RISC-V R0 組譯器,量小)→ E1(agent harness 骨架)→ B5(klayout
CLI)→ B7(LVS 裝置級)。動工前掃 pitfalls。

## A. 補上現代 SystemVerilog 前端(Ibex 能模擬、不能綜合)

現況(2026-12-13 已消解):舊 pin yosys 0.44 的內建 SV 前端不吃套件限定型別
(`ibex_pkg::alu_op_e`,第一錯點 `ibex_alu.sv:10`)→ **升級 yosys v0.71**(sby/eqy/mcy
同 tag 鎖步),v0.67 起內建 sv-elab(`read_slang`;slang 核心 v12.1)。決定紀錄與
旗標對照 = [sv-frontend.md](sv-frontend.md)。

- [x] A1 決定紀錄落檔 `docs/sv-frontend.md`(read_slang × vendored Ibex 實驗:12,537
      generic cells、3 秒、零 patch)
- [x] A2 vendor 四件換 pin:yosys/sby/eqy/mcy → v0.71(上游 tag 慣例已改 `v0.x`)
- [x] A3 `builder/yosys.sh` 改寫 CMake(prefix 特例、`abc/.gitcommit` 改 hex gitlink、
      vendored .pc 接線、autotest.sh mkdir 鎖);eqy.sh 適配 v0.71 yosys-config;
      smtio bitwuzla patch 不再需要(v0.71 原生)
- [x] A4 組件接線不變(yosys 名稱/group 相同),兩平台離線建置驗證
- [x] A5 verify 72 項:新增 `read_slang` 綜合 Ibex gate;SERV / mac16 / counter /
      asap7 全鏈不退步(兩平台 regression 對照綠)
- [x] A7 兩平台驗證:Linux docker 斷網(verify 72/0/0 + regression 64/0/0 + audit)+
      darwin baseline;pitfalls 更新(`write_smt2` 需 async2sync、bitwuzla patch 消解、
      magic Linux 連環雷、sby v0.71 click/timeout、yosys 生成式測試 Makefile)
- [x] A8 文件同步:MVP / offline-rebuild / agent-benchmarks §3.3(標已消解)/
      regression driver 移植(MK_TEST_DIRS → make prep → `make all summary`)
- [x] A6 Ibex 進 OpenROAD:sky130hd P&R e2e(read_slang 綜合 → P&R → GDS → Magic DRC 0)
      → 第二個「RTL → GDS」真設計基線(regression `e2e/orfs-ibex`/`-drc`;設計 =
      tests/orfs/ibex 三檔 + builder/orfs.sh materialize vendored Ibex v2.1.0,
      ORFS 26Q4 原生 `SYNTH_HDL_FRONTEND=slang` 路徑,ORFS 樹零 patch)

## B. Phase 7:ORFS + sky130 + KLayout 消費端

- [x] B1 ORFS 26Q4 的 `flow/{Makefile,scripts,util,test}` + 小設計子集進 core
      (`vendor/src/orfs` 1.2 MB;whitelist = gcd/riscv32i × src/sky130hd;platforms 歸 external)
- [x] B2 sky130 消費端:`builder/pdk-sky130.sh`(驗 manifest → volare 解到 `share/pdk/sky130`
      + ORFS sky130hd platform 解到 `share/orfs/flow/platforms/`;platform 打包進 external repo
      = 單一 commit `0469eab4b`,upstream 的懸空 symlink `rcx_patterns.rules → sky130hs/`
      以實體檔取代)
- [x] B3 KLayout 消費端:`builder/klayout.sh`(external repo `install.sh` 裝 wheel 0.30.14
      + `bin/klayout` shim:`-b/-v/-r <py>/-rd` 支援 def2stream 全鏈)+ GDS 讀回 gate
- [x] B4 `environment` 設 `YOSYS_EXE` / `OPENROAD_EXE` / `OPENSTA_EXE` / `KLAYOUT_CMD` /
      `KLAYOUT_EXE` / `PDK_ROOT`;ORFS sky130hd/gcd e2e 全綠,**Magic DRC 0**,
      **netgen LVS "Netlists match uniquely"**(gate 級 blackbox 配方,見 tests/orfs/README.md;
      裝置級 = 已知限制)
- [x] B6 external mirror 缺漏時的建置行為:builder 對 mirror 缺失 **die 帶補救指引**
      (不靜默少料);audit-offline.sh 對 pins 獨立檢查(mirror 在 = 驗 commit+manifest,
      缺 = SKIP 帶理由)
- [ ] B5 `klayout` 命令列執行檔的取得方式(ORFS 內附 klayout DSL deck `.lydrc/.lylvs`
      需要 CLI binary;wheel 只有 Python 模組。現況:DRC/LVS 走 Magic/netgen × sky130A
      替代;若要 deck 本尊:external repo 另備 binary 或源建 without-Qt — 評估中)
- [ ] B7 LVS 裝置級比對(magic 合併多腳裝置 vs CDL 逐一裝置;候選:OpenLane 特調
      setup / 源碼級調研)— 非 signoff 阻塞(gate 級已 match uniquely)

## C. Linux 驗證收尾(2026-12-13)— ✅ 完成

- [x] C0 fresh-tree 雷(Cython/Tests package、numpy 15 個 tests/ 子套件;含一次「還原路徑
      少一層」的二過)— 詳 docs/pitfalls.md「slim 規則的潛伏雷」
- [x] C1 docker 斷網全量:verify 71/0/0 + regression 54/0/0 + audit PASS(run #11;
      共 11 跑 — 前四次倒在 pypkgs slim 雷,再四次倒在 magic 的 Linux 裸機雷:
      makedbh shebang、MCPP 退化成 cpp、LDFLAGS 被清空、tclmagic.so 的 `-lm -lz`,
      全進 pitfalls「magic 連環雷」段)
- [x] C2 `docs/regression-baseline-linux-arm64.md` 重產(git 欄記 a4bbff062 容器樹來源)
- [x] C3 README 的「Linux 驗證進行中」註記改為現況表述

## D. Phase 9:RISC-V 軟體工具(由小到大)

- [x] D1 R0:`tools/rvasm.py` RV32I/E(+Zicsr)兩趟組譯器(純 python stdlib,離線)
      → `$readmemh` hex / raw bin;verify +4 gate(77→81):enc-base 手推金值、
      expand 偽指令/指示詞/稀疏 .org、錯誤偵測 ×4 例、**SERV 實跑組譯產出 e2e**
      (`tests/rvasm/serv_run.S` 迴圈求和 1..5 + lui → dbus 0x100F;ABI 名、
      %hi/%lo、.word/.byte/.ascii/.align/.org、rv32e 暫存器面檢查;金值方法見
      tests/rvasm/README.md)。Ibex 側 sim TB = 後續(D1b,先不開)
- [ ] D2 R1:binutils(`as` / `ld` / `objcopy`;來源 ~25 MB,評估進 core)
- [ ] D3 R2(external、optional):GCC cross + picolibc

## E. Agent 評測 harness

- [x] E1 `tools/agentbench/` 骨架:`verify / run / report / selftest`、`task.yaml`
      (taskpack 契約:public/private 隔離、validity 閘、verifier 清單、預算秒數)、
      `profiles.d/core.yaml`、`verifiers/sim-iverilog.sh`、results 目錄(gitignored,
      report 出 markdown);demo 題 sum1to5 + selftest 四斷言 = verify gate
      (81→82)。**AB1 的「轉錄 VerilogEval 公開集」= E1b,未做**(鐵則 3 產生器);
      工具呼叫計數 shim = AB1b
- [x] E2 轉錄 **CVDP 公開題**(VerilogEval 棄用 — 題型太簡單;計畫 =
      [cvdp-plan-v1.md](cvdp-plan-v1.md))— **AB2 完成**(2026-12-13 深夜):
      產生器 `tools/make_cvdp_taskpack.sh`(鐵則 3,決定性轉錄;契約 v2 =
      params 萃取 / param_sweep 多組態 / srcs 固定依賴 / params-as-env 匯出)+
      **全量 209 題**(302 可機判面經契約過濾;93 題拒收全歸類:cid007 37、
      計算型參數 21、官方不可重現組態 11、缺依賴 1、無 TB 23)+
      `verifiers/cocotb2.sh`(results.xml 機判;plusargs sweep ×10 seed 固定 /
      param_sweep 逐值 build 計總)。**驗收:stub-copy 兩次 run 209/209 零差 +
      分數檔 docs/agentbench-cvdp-baseline.md**;正向控制 = penc good PASS /
      bad FAIL、16qam PASS、**CLA_0005 手解 PASS**(context 修復流)、
      scrambler sweep 機械面。**agent 端真 run(外部 coding agent)= runner
      端,不入 repo**;工具呼叫計數 shim = AB1b
- [ ] E3 版本漂移鑑別:暫時並存 variants,差異逐筆歸類(工具能力 / 題目側 / 我們的包裝)
- [x] E4 cocotb 1.9.2 vs 2.0.1(+pytest 8.3.2)差異鑑別與消解 —
      CVDP 前置;**E4a 落地**(2026-12-13):組件 `cocotb2-variant` →
      `_variants/cocotb2/`(無 pip:build_meta/flit build wheel + zipfile;
      踩雷與修法 = pitfalls「E4a」兩列);**E4b 鑑別完成**(2026-12-13 深夜):
      counter + SERV 兩真 fixture(1.9 TB 原碼)× 2.0.1 全綠,差異清單 7 筆
      逐筆歸類([cvdp-plan-v1.md](cvdp-plan-v1.md) §3 — env 契約
      PYGPI_PYTHON_BIN + LIBPYTHON_LOC + COCOTB_TEST_MODULES/COCOTB_TOPLEVEL,
      TB API 面 = 零改寫);**E4 決策定案**(2026-12-13):CVDP 評測面走
      variant(cocotb2 verifier)= 評測層常駐 pin,core pin 1.9.2 不動
      (§3「Pin 決策」;執行驗證 = E4b fixtures + AB2 種子控制組)

## F. 自我改進迴圈(AB5;計畫 = [self-improve-plan-v1.md](self-improve-plan-v1.md))

迴圈 = 固定測量面(CVDP 209 零差基線 + AB3/AB4 seed)→ run ×2 → 逐題 diff 歸類 →
修一個變因 → 三件套回歸 → 分數檔入帳。反思與分類學見計畫 §1/§2;五構面
(①建置更快 / ②品質更穩 / ③錯誤更少 / ④流程更順 / ⑤agent 解題)baseline → 新值
對照表見計畫 §4b,跨迭代彙總帳本落 [baseline-metrics.md](baseline-metrics.md)。

- [ ] [基線 ①] `builder/common.sh` `run_component` 補逐組件耗時記錄 + 實測
      darwin/linux 全量冷建與暖迭代 `tools/build.sh` wall time(不開 ccache 為
      全測判準),補齊 `docs/baseline-metrics.md` ① 現值
- [ ] [基線 ②⑤] AB3(`sky130/gcd-floorplan` 1 題)與 AB4(`adb/mux` + `ahuja`
      2 題)補跑 stub 兩次 run 零差基線,補齊 `docs/baseline-metrics.md` ⑤ 下限
- [ ] SL0 分類感測 `[②③]`:result.json `class` 欄位(validity/compile-error/
      tb-fail/timeout/harness-error)+ report 聚合 + 分數檔重產(209 題 verdict
      零差)+ 五桶首份計數入 `docs/baseline-metrics.md`
- [ ] SL1 chaos 閘 ×4 進 verify `[②④]`(掛死→行程群組終止零殘留/白名單拒收/stub
      無產物拒收/SIGPIPE 全量落盤;verify 89→93,<60s)
- [ ] SL2 轉錄時自檢 `[②③④]`:公開解正向控制(ADB 類)+ stub 煙囪「sim 有跑」
      (CVDP 類)+ 萃取器合成樣本自檢;重生 pack 零差(僅允許 `harness-error` 降)
- [ ] SL3 解鎖桶 `[②③⑤]`:cid007 synth/lint verifier(+37)、計算型參數(+21)、
      NONDET seed 重判(+11)→ pack 209 → ~270(其餘題零差)
- [ ] SL4 A/B harness diff 協議 `[①②③④]`(變更即舊版 vs 新版逐題 diff +
      build wall-time 對照,摘要落 `docs/baseline-metrics.md`)
- [ ] SL5 agent-in-loop `[②③⑤]`:確定性 agent + 回饋重試 → 第一個高於 stub 的
      能力分數(CVDP 209 + AB3 + AB4;附逐題失敗 class 分布且 `harness-error=0`、
      兩次 run 零差)+ 工具呼叫計數 shim(AB1b)

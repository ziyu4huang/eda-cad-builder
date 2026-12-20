# TODO 清單

> 按「一件事一個勾」拆;完成即刪列並在 commit 說明。路線圖總覽見 README,
> benchmark 面的差異清單見 [agent-benchmarks.md](agent-benchmarks.md) §3.3。

## 下個 session 起點(2026-12-19)

**最新狀態**:交接文件 = [handoff.md](handoff.md)(每次交接整份覆寫;先讀它)。toolchain
面穩定(兩平台斷網全綠 @ `cfdcba8da`,詳 [regression-baseline-*](regression-baseline-darwin-arm64.md));
活躍帶在 §F 自我改進迴圈:toolloop-2 之後 63 題面 **53 / 63**,toolloop-3(任務書生成側
紀律)中途作廢,SL5-b ③ harness 側已落地(`ab.py feedback` 失敗情境)。
**建議動線**:toolloop-4(同 14 題、只換回饋帶失敗情境;並發 ≤ 2)→ 依結果決定 SL5-c 全量
268 題;並行 = §G ADB agent 面 50 題 / RTLLM 40 題。動工前掃 pitfalls。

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

- [x] SL4 A/B harness diff 協議 ✅ 2026-12-16:`ab.py sweep`(全 pack 逐題 run,基線掃描
      從 repo 即可重現)+ `ab.py diff <舊> <新>`(依題分數逐題 diff;PASS→FAIL = rc 1);
      首次實跑 = 本輪 harness 變更(feedback / rounds / 呼叫計數):stub 面 **268/268
      零差**、agent 面 **63/63 零差**(摘要 = baseline-metrics §6)
- [x] SL5 前置 ✅ 2026-12-16:GLM-5.4 探針 = CVDP 60 分層 **36/60(60.0%)** +
      AB3 1/1 + AB4 0/2 = **37/63(58.7%;終態更正後)**;報告 = [agentbench-glm54-probe.md](agentbench-glm54-probe.md)
      (含 runner 契約實測調參:stall ≠ 死亡、45 分預算 / 90 分硬停、output-token-max 根因)
- [x] SL5 agent-in-loop `[②③⑤]` ✅ 2026-12-16(63 題分層樣本面;全量 268 待排):
      harness 回饋通道(`ab.py feedback`,private 判決訊號白名單過濾,level =
      outcome / assert)+ `run --rounds` + AB1b 工具呼叫計數 shim + selftest 十斷言;
      **單發 37/63 → feedback-1 48/63(45 分預算內 45)→ feedback-2 49/63**,
      `harness-error=0`;AB1b 首批 = 工具呼叫中位 7/派、token 中位 38.5 萬/派;
      「兩次 run 零差」= 量測管線對固定落盤產物零差(run2≡run3≡run4,63/63);
      runner 協定 v2(每嘗試獨立目錄、`DONE` 快照收案、收案後全量重驗)= 探針報告 §5/§8
- [x] SL5-b ① 開放工具迴圈 `[②③⑤]` ✅ 實跑 2026-12-17(結果 = 零增益 + 瓶頸判定):
      harness `ab.py selfcheck`(compile / lint / synth 面積 / sim 自備 TB / spice;呼叫預算 =
      AB1b agent 端計數;selftest 十二斷言)+ 相對 `--roots` 依賴源修復;SL4 A/B 零差
      (stub 275/275、agent 63/63)。同 14 個 FAIL 題各派 1 次 → **0 / 14**(45 分口徑亦 0),
      63 題面 **49/63 不變**;自檢 23 / 280 次、洩漏稽核 0、`harness-error=0`。
      **瓶頸不在工具**(工具呼叫 129 次合計 14.6 秒):完成的模型請求 69% 時間在等首 token
      (`variant max` 每步思考 5–20 分),自備 TB 16 次 sim 13 次通過卻全錯(自證)=
      計畫 §1.2 F18–F25、探針報告 §9
- [x] SL5-b ② 降思考量 `[②③⑤]` ✅ 實跑 2026-12-19(`variant` max → high、並發 ≤ 4;同 14 題、同任務書):
      **4 / 14**(String_to_ASCII、static_branch_predict、vga_controller〔功能 + 面積閘〕、analog mux)
      → 63 題面 **53/63**;45 分口徑 **1/14**;`DONE` 0 → 12、自檢 23 → 110 次;等首 token 中位
      668 → 2 秒、時間佔比 69% → 14%(假設「每步思考量」成立、「併發排隊」不成立);但
      `finish_reason=length` 7 次復發、token **5.19M → 50.1M**(×9.6);工具呼叫超額 2 題
      (49 / 65,上限 40);對帳零差、洩漏 0、`harness-error=0` — 計畫 §1.2e / F26、探針報告 §10
- [ ] SL5-b ④ 生成側上限 — **toolloop-3 中途作廢(2026-12-19;探針報告 §11)**:變因 = 任務書
      「單次寫檔 ≤ 150 行」+ 預算 75 / 硬停 105 分 + runner 端 `sc` 硬上限 25;14 題收 6 題即依指示
      中止 → **0 / 6**(45 分口徑 0 / 5、75 分口徑 0 / 2),單回應 ≥ 5 萬 token 仍 9 次、`length` 4 次、
      String_to_ASCII 從 PASS 退步 → **任務書的長度紀律對生成階段無強制力、放寬預算無翻轉**。
      殘項:單回應輸出上限須由平台 / runner 端強制(F10 生成側);剩 8 題不續跑;子代理並發上限 = 2
- [ ] SL5-b ③ 回饋帶「可重現的失敗情境」:**harness 側 ✅ 2026-12-19**(`ab.py feedback` assert 級
      對 cocotb 面每個失敗測例列失敗點前最後 24 個頂層訊號變化 + 基準值 = 可在自己 TB 重現的刺激;
      verifier 落 `trace-cocotb2/*.vcd`,CVDP 實測 1–32 KB、wall 差 < 0.1 s;outcome 級 / PASS 不回、
      `--no-trace` 關;selftest 第 18 斷言;探針報告 §11.5)。**agent 面未量** = toolloop-4
      (同 14 題、同 toolloop-2 協定,只換回饋帶情境;並發 ≤ 2);tb-print 面(RTLLM / VeriScope)未接
- [x] ahuja pack 公開 deck ✅(2026-12-17 `44f8efa14` 補進 3 個 `tb_*.spi`;toolloop-2 任務書已帶「跑公開 testbench」)
- [ ] SL5-c 全量 268 題面的 agent run(成本 = 億級 token;先跑 SL5-b 再排)

## G. Benchmark 收錄擴充(2026-12-16 VeriScope 落地後的後續線)

- [x] VeriScope 轉錄 ✅ 2026-12-16:**501/568 題**進 `tools/agentbench/taskpack/veriscope/`
      (CC BY 4.0;`tools/make_veriscope_taskpack.sh` 決定性轉錄 + 來源快取
      `vendor/src/veriscope-fixture/`)。拒收 67 題全歸類 = 61 退化 TB(TB 不例化
      DUT,交什麼都過 — 上游品質問題)+ 6 不可解(4 保留字/非法識別字埠、2 TB
      要求 problem.md 未宣告的埠)。QA:手解 3 題 PASS / 錯解 FAIL / stub 全量掃描
      501 題零 PASS 零 harness-error / check 776 pack 零外洩。後備 = 官方 pin
      (Icarus 12.0/Yosys 0.33)漂移鑑別一輪(機判面 core v13 已能跑)
- [x] ADB scaling 2→**50/50**(47 題跨平台 + 3 題 `platforms: [linux]`)✅ 2026-12-17:
      `tools/make_adb_taskpack.sh` + `tools/agentbench/adb_transcribe.py`(S0 單元自檢 36
      斷言恆開)。**不是逐題手工** —
      private/ = 官方 verifier image 鏡像(tests/Dockerfile COPY 行為準),只改寫容器路徑:
      Python 以 AST 做**角色分析**(容器路徑常量兼 needle 與路徑兩種身分:定義 / 路徑位置
      → harness env,needle 位置 = bench 原文替換鍵 / `re.*` pattern / dict key / `in` 左側 /
      helper 引數位置的 deck 指引 f-string →
      保留容器路徑字面值;跨行隱式串接以全檔 byte 偏移處理),shell 引號感知;殘路徑 / 形態
      不明 fail-closed。官方結構閘 `check_circuit.py` 取自 base image 原文(GHCR registry API
      拉層 → `tools/agentbench/verifiers/adb/`),逐題旗標在 gate.sh;deck 裡未經 verify.py
      替換的容器路徑由 ngspice shim(`adb_deckfix.py`)解析。verifier 讀官方 `reward.json`:
      solved ⇔ 全 checks 過,`partial` 進 metric 層。雙向自檢 = 官方解必 PASS + starter 必
      FAIL;mux、mixer 的確定性檢查與官方 reference 逐位數相同;預算 900s = 最慢正控 wall
      (darwin 190s)的 4.7×。**兩個發現 + 對策**:gilbert-cell-mixer = **官方 ngspice 連 FFTW**
      (無 FFTW 的內建 FFT 峰值低估 8% → 已 vendor fftw 3.3.11 + `--with-fftw3`,題目回收);
      fd-two-stage-miller / high-psrr-bandgap / pll-charge-pump = **平台數值差**(macOS libc
      亂數流餵 `.option seed` 的 MC、libm 收斂路徑 → 官方解在邊際檢查不過;Linux PASS;與
      ngspice 版本無關)→ 標 `platforms: [linux]`(`PLATFORM_ONLY` 表;平台閘 = 其他平台
      SKIP 不計分)。**授權 = 內容 CC-BY-NC-4.0,
      商業使用需書面許可** — 此 family 不進商用部署面(NOTICE 已載)
- [x] RTLLM **40/50** ✅ 2026-12-17:`tools/make_rtllm_taskpack.sh`(MIT;
      `vendor/src/rtllm-fixture/`);sim-iverilog + `srcs: private/ts.v`(官方 vcs
      `-timescale=1ns/1ns` 等義前導);真管線自檢 40/40 PASS、stub 40/40 FAIL。10 題
      fail-closed 拒收 = 8 題官方參考解在 iverilog 下不過自家 TB(radix2_div / asyn_fifo /
      calendar / alu / clkgenerator / signal_generator;ring_counter、freq_divbyeven 為 TB
      在 iverilog 的 elaboration / 語法錯)+ 2 題參考解模組名與描述不符(adder_pipe_64bit、
      multi_pipe_4bit)
- [x] ADB 對策落地 ✅ 2026-12-17:(c) **vendor fftw 3.3.11 + ngspice `--with-fftw3`**(靜態
      連結;builder 兩道檢查 + verify gate「ngspice fft 走 FFTW」對拍;mixer 回收、7/7)
      (d) **平台閘**(`task.yaml` 的 `platforms:`;ab.py verify/run/sweep/report/diff/feedback:
      非支援平台 SKIP rc 3 不計分、agent 不執行;`--allow-platform` 強制評分供自檢)
- [ ] ADB 後續:(a) agent 面實跑(50 題;3 題僅 Linux 計分;官方時限 2h/題 → runner 預算
      另訂)(b) agent 端 selfcheck 加 `struct` kind(官方環境的 agent 自己跑得到 checker =
      公開面:pack 的 `public/opt-analog-arena/` 補 checker + 白名單)(e) 全量自檢進
      週期性流程(`--selftest` 目前各平台手動跑;Linux 端只有 verify gate 抽樣)
      (`--selftest` 目前各平台手動跑;Linux 端未進 verify gate)
- [ ] AnalogLayoutWorld 轉錄(2026-12-16 已開源;快取 =
      `vendor/src/analoglayoutworld-fixture/`):40 題 SKY130 layout(Apache-2.0 預設;
      31 題承 ADB 內容 = CC-BY-NC-4.0、3 題 LOADBench = CC-BY-4.0、2 題 AJC =
      Apache-2.0 — 逐題 NOTICE);每題自含 `tests/`(tools/ = canonical verifier 副本)
      → 需新建 layout verifier(DRC/LVS/PEX;KLayout/Magic/netgen/ngspice 工具面 ✅,
      接線未做 = B7 後置);gdsfactory 缺(官方 authoring 工具,轉錄或可繞)
- [ ] ICLayout-Bench sky130 子集轉錄(dataset 快取 =
      `vendor/src/iclayout-fixture/`,data.parquet 185 KiB;repo 856 MB = 框架不入
      core):92 公開題 / 4 開源 PDK(FreePDK45/GF180MCU/IHP SG13G2/SKY130A),
      core 21 題 = 標準榜;讀 parquet 需 pyarrow(stage 未裝);同樣需新建 layout
      verifier;前置 = PDK 盤點(external repo 形態)
- [ ] TicTacBench(30 題,時序收斂 — 工具面 sby/OpenROAD/OpenSTA ✅、LibreLane 缺):
      **已開源(`observerw/TicTacBench`)但無 LICENSE 檔 → 不收**,待官方授權聲明
- [ ] PDAgent-Bench **PlaceReasoner-Bench 16 題**(2026-12-16 判決改分層;HF 開源
      dataset `fenggev566/PDAgent-Bench_open` = mixed-open-source,QA 面快取 =
      `vendor/src/pdagent-open-fixture/`):全開源流程(Yosys+OpenROAD+Nangate45+
      FakeRAM,collateral 逐設計自含 `.v`/SDC/LEF/LIB/兩個 floorplan DEF)、post-route PPA
      機判、8 設計 × 2 die 比例 — 正中 AB3 後段。**collateral 實測 588 MiB(2026-12-17)**:
      四小設計 bp_fe 30.0 / ethernet 29.8 / bp_be 46.3 / VeriGPU 53.4 MiB(= 8 題)為
      core 候選,ariane133 151 / ariane81 134 / swerv 76 / vga_lcd 68 MiB(= 8 題,428 MiB)
      → external repo。下游流程(macro placement 之後的 std-cell place / CTS / route /
      timing repair)腳本在作者 repo `fenggev56/OpenLayout`,dataset 未附 → 需取得並轉錄為
      `orfs-nangate45` 類 verifier 才能對照官方 PPA(paper Tables 6/7);Nangate45 platform
      已隨 collateral 自帶(不必另做 platform repo)。QA rubric 面 122 題(LLM judge)與
      vendor 腳本題 178 題(商用工具)= out-of-wall 不收;sta 11 題可機判面 = 0(有 answer
      的 7 題全帶 PNG、無圖的 4 題 answer 官方抽空)。論文 arXiv 2606.17253(v8)
- [x] **Flash 子代理並發派工收錄**(2026-12-20;`tools/dispatch.ts` 佇列 + 隔離工作樹)— RTLLM 40→48、VerilogEval 310/312、FVEval 262/379、CorrectBench 153/156 已整合;**RTL-Repo 不收**(實為單行 next-line 補全 1174 題、上游零功能驗證、只比文字相似度 — 探針實測錯行可得 73.6 分;報告 `_builds/dispatch-reports/rtl-repo.md`)
- [x] **子代理評估後不收(留痕)** ✅ 2026-12-20:① **RTL-Repo**(AUCOHL)— 實為單行 next-line 自動補全 1174 題(中位 29 字元),上游零功能驗證(無 TB / synth / lint),只比文字相似度;探針實測錯行可得 73.6 分 → 與「成果可機判」基準不同質。② **OpenRTLSet**(UIUC-ChenLab)— 是訓練資料集(第三方 RTL + LLM 逆向生成的描述),無題目規格、無配對 TB、無官方參考解;上游自己的評測是外掛 VerilogEval(本 repo 已收);逐樣本混 GPL v3。③ **razavi-bench**(Arcadia-1)— LICENSE §3 明文禁止再分發題目材料、禁止併入第三方 evaluation suite(Razavi / IEEE 的許可不可轉授);且 50 題為多模態純問答、靠 LLM 評審,無可離線機判的交付物。④ **VeriThoughts**、**assertion_data_for_LLM** — 無 LICENSE 檔(見候選清單 §2.3)
- [x] **offline 打包目標調研** ✅ 2026-12-20:arXiv + GitHub 高星掃描 →
      [benchmark-candidates.md](benchmark-candidates.md)(授權初判:VerilogEval = MIT、
      FVEval = Apache-2.0 已驗;razavi-bench = 自訂分層待細讀;VeriThoughts / 
      assertion_data_for_LLM 無 license = 拒收留痕)。DFT/CDC 缺口確認真空白
      (觀察 Si2 LBC / 自造二擇一)
- [x] RTLLM **拒收題回收** ✅ 2026-12-20:40 → **48/50**(Flash 子代理於隔離工作樹執行,主樹重驗:`--check` 0 mismatch、正控 48/48 PASS、stub 48/48 FAIL)。回收 8 = 通則 `$readmemh` 內聯(asyn_fifo / calendar / alu / signal_generator — 沙箱無資料檔)+ TB_FIXES(clkgenerator 取樣 race、freq_divbyeven `checker` 保留字)+ REF_TOP_RENAME(adder_pipe_64bit、multi_pipe_4bit);維持拒收 2 = radix2_div(參考解真算錯)、ring_counter(TB 無條件印 Passed)。⚠ clkgenerator 動到官方 TB 時序(取樣移半週期中點;stuck-clk 負控 FAIL)= 判斷題 — **使用者裁決(2026-12-20):照收,NOTICE 有記錄即可**。原計畫說明保留如下 —— **拒收題回收評估**(2026-12-20 更正:快照 pin `51ed553d0` = 上游 v2.1 HEAD,
      已無版本可追;40/50 的缺口 = 10 題技術性拒收,上游 v2.1 仍未修):逐題檢視 8 題
      「官方參考解不過 iverilog TB」— 若屬 vcs/iverilog 語義差(TB 相容性)→ 轉錄器加
      per-題 TB patch(決定性、記錄於轉錄器,upstream 換版時 rebase)= patch 慣例的
      benchmark 版應用;若屬真設計錯誤 → 維持拒收。2 題模組名不符 → 評估 V2 正規化
      放寬(正控自檢守門)。目標 40→50;全量雙向自檢照動線
- [x] **CVDP 擴收 ✅ 2026-12-20**:`cvdp_agentic` 157 → **162/167** 題(agentic 91 / heavy 66 → 71),GLM-5.4 子代理於隔離工作樹執行。
      上游未釋出參考解 → 驗證層級 = 初步(全數走 ab.py:起始檔交付判 FAIL、HARNESS 0;主樹抽樣確認
      官方 pytest 跑到 cocotb 測例)。不收:commercial 分集(xrun)、comprehension(無 harness)、
      heavy bundle 超過體積上限的題、需 `cocotbext` 的 1 題。
      **續(2026-12-20,使用者裁決)**:bundle 改放 external submodule `vendor/external/cvdp-heavy/`
      (repo `eda-cad-builder-bench-cvdp-heavy`,35 個 / 296.9 MB,已 push;`.gitmodules` 三個 URL
      一律 HTTPS),體積上限 30 → 200 MB → 另收 learn_fpga 1 + cva6 4 = 5 題(負控:0 PASS、0 HARNESS);
      SoomRV(1 GB)仍不收。learn_fpga 超 GitHub 單檔 100 MB → 切 `.part-*`(不用 LFS,轉錄器自動串接)。
      原計畫說明如下 —
      CVDP **v1.1.0 擴收**(2026-12-20 盤點:快照 pin 已是 HF v1.1.0 = 上游最新
      release;基建 v1.2.2 = runner 版本非 dataset 版本;真正缺口 = 我們只收了
      **7 個分集中的 1 個**):現有 = nonagentic_cg_no_commercial(302 題 → 收 268);
      未收 = agentic_cg(commercial 2.1MB / no_commercial 3.5MB)、
      agentic_heavy_cg(0.47/1.4MB,v1.1.0 新)、nonagentic_cg_commercial(3.5MB)、
      nonagentic_code_comprehension(1.05MB)。判分面 = TB 驅動,上游未釋出
      reference solutions 不影響(現有 268 題同況)。工程 = `make_cvdp_taskpack.sh`
      分集參數化 + agentic 題多檔/patch 交付形態(taskpack schema 擴)+ 全量雙向
      自檢;no_commercial/commercial 重疊題集先對照去重
- [x] **slang v11.0 進 repo**(獨立 SV driver + `pyslang 11.0.0`;+ fmt 12.1.0、pybind11 v3.0.4)✅ 2026-12-20:
      零 patch(第三方以 `FETCHCONTENT_SOURCE_DIR_*` 指向 vendor)、271 秒建置、verify gate ×3(125 → **128 項**)。
      動機 = RTL-BenchLS 的開源評分路線;綜合前端仍是 yosys 內建 `read_slang`(docs/sv-frontend.md 補記)。
      **sv2v 維持排除**(2026-12-13 既有決定;第二輪調研時誤建議「收」,已更正)。Linux 未驗(收集期)。
      darwin 全量 verify **128 pass / 0 fail**(2026-12-20)。
- [ ] **RTL-BenchLS 收錄**(2026-12-20 第二輪調研;8★,資料 CC BY 4.0 / 程式 MIT):18,851 題、
      12 任務、formal 等價評分。**先做可行性探針**:取 `balanced_20` 一個切片裡的少數 Direct 題
      (1.1 / 2.1 / 3.1),用 HF 上對應 shard 還原 → 官方 `artifacts.py stage --backend open_source`
      → 我們的 yosys(v0.71 內建 read_slang)+ iverilog 跑 `evaluation.json` 的指令,確認正控 PASS /
      負控 FAIL;通過才寫轉錄器。資料集 14.45 GiB raw(`module-formal` 佔 12.6 GiB、35 個 shard)
      → 切片成品走 external repo(比照 cvdp-heavy)。不收:需 Conformal / JasperGold / VCS 的題、
      TinyGPU 的 sv2v point。
      **探針進度(2026-12-20)**:license 綠燈;評估索引 19,497 份清單逐份記 `open_source.tool` 與
      `state` — `controls_verified` 者約 18,000 題(1.1 705/781、1.3 9696/10997、2.1 1296/1353、
      3.1 1564/1704、2.3 1669、3.3 1648、3.2a 36、3.2b 110/152、3.2c 603、2.2 33、3.4 521)。
      已實測一題(工具標記「Yosys」,`clk2fflogic` + SEC runner):官方 `artifacts.py stage` → 我們的
      yosys v0.71 跑 `evaluation.json` 指令,正控 `equivalent`、突變體與空殼皆 `non_equivalent`,
      單題 < 0.1 秒、全程離線。
      **探針完成(2026-12-20),四條路線結論**:
      - 「Yosys」SEC(`run_checked_sec.py`,`clk2fflogic`):正控 `equivalent`、突變體與空殼
        `non_equivalent`,< 0.1 秒 ✅
      - 「Yosys」保留腳本(`equivalence.ys`:`read_verilog -sv` → `miter -equiv` → `sat`;2.1 / 3.1 各
        1,150 題的 `s1p` 系列):正控 `SUCCESS`、官方負控 `model found: FAIL!` ✅
      - 「Yosys/Slang」(`module_formal.py`,評估器以 `yosys -m <slang 外掛>` 呼叫):**我們的 yosys v0.71
        內建 `read_slang` 即可** — 只需一個濾掉 `-m <外掛>` 參數的 shim(不改上游評分器);正控
        `score=1`、官方負控 `score=0`、提交路徑(參考檔 → 1、突變檔 → 0)各約 1 秒 ✅
      - 「Icarus」路線:上游硬釘 **Icarus 12.0**(`:ivl_version "12.0 (stable)"`),我們是 13.0 →
        評估器回 `inconclusive` 不執行 ❌ 不收(約 576 題,多在 1.3)。
      **體積**:Direct 三任務(1.1 / 2.1 / 3.1)開源路線共 **3,547 題**,評估套件 469 MiB + 題目檔 81 MiB
      ≈ 550 MiB(→ external repo);往返 1.3 的評估套件 **16.5 GiB**(9,140 題)→ 之後用
      `balanced_20` 切片(一片約 820 MiB)。探針產物在 `_builds/rtlbenchls-probe/`(約 30 GB,含
      全部 shard 還原;收錄時的重生基礎,不進 git)。
      **⚠ 待使用者裁決(授權)**:題目設計來自上游資料集 — 1.1 依 `source_label`:RTL-Dataset-RTLPP、
      RTL-Dataset-MG-Verilog、OriGen-processed、AutoVCoder-processed、SEC-Flow-Star-repos(NVDLA hw、
      basic_verilog、openc910、oh…)、直接取自 GitHub / OpenCores 的 58 個 repo;2.1 / 3.1 是 1.1 的
      子題(經 `parent_id` 追溯)。四個「LLM 訓練資料集」來源的授權鏈未查證 → 發布 external repo 前
      逐一核對,查不清的就只收可直接追溯的 repo 來源題。
- [ ] **RTL-BenchLS 收錄實作**(探針已過;待上面的授權裁決):官方評分器(MIT)以 fixture 快取進
      `vendor/src/rtlbenchls-fixture/`、資料(題目檔 + 評估套件)走 external repo、轉錄器產 taskpack
      (public/ = 題目輸入、hidden = 參考設計與評估套件)、verifier 殼 = 官方 `artifacts.py stage
      --control submission` + 照 `evaluation.json` 執行(注意 commands 有 argv 清單與整行字串兩種形態)
      + yosys shim;`score == 1` 才 PASS。
- [ ] **自造 ORFS 調優題**(依據 ORFS-Agent,BSD-3):小規模 3 個設計 × 2 個目標
      (wirelength / effective clock period),agent 交 flow 設定 → OpenROAD 指標機判;每次 flow 數分鐘
      → runner 預算要先標定。排在 RTL-BenchLS 之後。
- [ ] 新候選收錄(順序照 [benchmark-candidates.md](benchmark-candidates.md) §2.1,
      每案走 eda-bench-collect 全動線):VerilogEval(MIT)→ CorrectBench(MIT)→ 
      FVEval(Apache-2.0)→ RTL-Repo(Apache-2.0,repo 級多檔 = taskpack 形態要擴)→
      HLS-Eval(AGPL-3.0 標注)→ FloorSet(Apache-2.0)→ OpenRTLSet(Apache-2.0)→
      razavi-bench(先細讀分層條款)→ NetlistBench
- [x] **HLS-Eval 15/146** ✅ 2026-12-20:只收 exit_code 面(官方 self-checking C TB 編譯 + 執行 rc==0,不需 Vitis);machsuite 10 + llm4pqc 5。**使用者裁決:照原樣收**(上游 repo AGPL-3.0,快取含上游自標授權未明的第三方內容)。主樹走 ab.py 全量:正控 15/15 PASS、stub 15/15 FAIL。QoR 面 = 商用 HLS 恆定缺口
- [x] **patch 標準化第二階段** ✅ 2026-12-20:物化 yosys(`autotest.sh` 並行鎖)、z3(`<format>` 相容層)、boost(刪 `histogram/build.jam`)、numpy(`distutils` msvc import stub;跨組件,由 pypkgs 套用)— 各與既有 `_builds` 建置樹逐位元組比對等價;magic 判定形態 3(makedbh 是 configure 生成物、值含安裝路徑)不做 patch。patch-replay 涵蓋 9 個系列並加「標頭不得含絕對路徑」閘;新增跨組件規則(目錄名 = 來源名)。餘下未物化 = 機械改寫段(xls MutexLock)與 (b′) install 後修正,已定調維持 —— 原計畫說明:**patch 標準化第二階段**
      (yosys autotest.sh heredoc、z3 std_format_compat.h、boost build.jam、magic
      makedbh、pypkgs numpy stub;清單與三形態判定見 patches/README.md)。
      機械改寫(xls MutexLock perl)與 (b′) install 後修正維持現形態 — 已定調

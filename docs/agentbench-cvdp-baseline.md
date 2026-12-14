# agentbench CVDP baseline 分數檔(AB2 驗收;**SL3 後測量面 = 268 題**,209 → 208 → 268 見下方測量面變更節)

> 2026-12-13;toolchain git `25c19ba70874c1cb3ca30541552a991075d98a1f`。**agent = `stub-copy`**(決定性 stub:
> `mkdir -p solution; cp public/src/*.sv solution/` — ctx 題複製原始未修檔,
> ctx0 題無產物)— 這是 **harness 重現性基線,不是能力宣稱**;真 agent run =
> `agentbench run --cmd <agent>`(runner 端,不入 repo)。
> 驗收(ledger §6 基線定義 3):**兩次 run 零差** = sweep1 ≡ sweep2,
> 逐題 overall/metrics/validity 完全一致(result.json 僅 ts/wall 異;SL3 後 268/268)。
> 規則:任何 harness/taskpack 變更後重跑對照本檔,verdict 變化 = 迴歸調查。

## 分數(stub-copy 基線)

- 題數:208(302 題 nonagentic 可機判面經契約過濾;SL2 轉錄自檢後 209 → 208:
  新拒 7 + 解鎖 6,歸類見 [cvdp-plan-v1.md](cvdp-plan-v1.md) §4 SL2 紀錄)
- PASS 0 / FAIL 208(ctx0 題 = validity 閘擋;ctx 題 = 原始檔過 TB 不掉;超時 1;
  兩輪 sweep1≡sweep2 零差 ✅ 2026-12-14,agent `stub-copy-s1`/`stub-copy-s2`)
- 超時:`cvdp_copilot_gcd_0023`(stub 觸發 TB 掛死,預算 300s 正常強制)

## 正向控制(非 stub;同一 verifier 的 PASS 面)

| task | solution | 結果 |
|---|---|---|
| cvdp_copilot_8x3_priority_encoder_0001 | 手寫 good(_builds/ab2-check/good)| **PASS**(plusargs sweep ×10;bad 解 → FAIL;兩次 run 零差)|
| cvdp_copilot_16qam_mapper_0001 | 手寫功能等價 model | **PASS**(`params: N=4`,100 測例 0.21s)|
| cvdp_copilot_Carry_Lookahead_Adder_0005 | **手解**(context 修復流)| **PASS**(100 測例;bug 集 = 管線操作數/組裝對調 ×3、carry 索引、done 吃 start、CLA C 鏈組合化 — cvdp-plan §4)|
| cvdp_copilot_scrambler_0001 | 手寫壓根錯解 | FAIL `tests=2 failures=2`(param_sweep 兩輪 build 計總機械面)|

## class 分布(SL0 分類感測,2026-12-14)

> 量測基準:`_builds/ab2-full/sweep1`(重判於 git `bd7541750`,指令:`output/stage/bin/python3 tools/agentbench/ab.py report --results _builds/ab2-full/sweep1`;不改寫既有 `result.json`)。`sweep2` 同步重判 **209/209 完全一致**(逐題 overall 與 class 零差)。

| class | 題數 | 說明 |
|---|---|---|
| `validity` | **142** | validity 閘擋下(ctx0 題 stub 無 `.sv` 產物) |
| `compile-error` | **12** | `cocotb2` build 階段 `iverilog` 編譯/elaboration 失敗(root module/參數不符或重宣告) |
| `tb-fail` | **53** | `cocotb2` sim 跑完且 `tests > 0`、TB 判準不過(`FAIL tests=T`,T>0) |
| `timeout` | **1** | `cvdp_copilot_gcd_0023`(預算 300s 強制終止) |
| `harness-error` | **1** | `cvdp_copilot_fsm_seq_detector_0023`(TB `import test_runner` 缺模組 → `FAIL tests=0 failures=1 errors=1`,0 測例執行、未產 `results.xml`) |
| **合計** | **209** | overall verdict 與下表逐題表 209/209 零差 |

- **與逐題表 gate 粗分對帳**:`validity-FAIL` **142** = `validity` **142**;`timeout-300s` **1** = `timeout` **1**(`gcd_0023`);`tb-FAIL` **66** = `compile-error` **12** + `tb-fail` **53** + `harness-error` **1**(= **66**,完全吻合)。
- **SL0 異常感測註記**:`cvdp_copilot_fsm_seq_detector_0023` 於 `private/tb/test_fsm_seq_det.py:4` 執行 `import test_runner` 炸 `ModuleNotFoundError`,cocotb 未跑任何測例即退出(`FAIL tests=0 failures=1 errors=1`),屬轉錄缺檔(`harness-error`,排入 SL2 轉錄自檢/修復)。另 `cvdp_copilot_radix2_div_0001` 雖於 sim 內跑完 1700ns 並測出 3 筆測資不符(`tests=1`,歸 `tb-fail`),尾段 `cocotb.result.TestFailure` 亦見 cocotb 2.0 API 相容提示,併記供 SL2 複核。


### class 分布(SL2 重判,2026-12-14;`39ea17a6f` 產生器 + 全量 stub 重判)

| class | SL0(209 題) | SL2(208 題) | 變化 |
|---|---|---|---|
| `validity` | 142 | **144** | +ping_pong_buffer_0001(依賴重複宣告修)+ 解鎖題淨值 |
| `compile-error` | 12 | **11** | −ping_pong_buffer_0001(修復)|
| `tb-fail` | 53 | **52** | 拒收題淨值 − fsm_seq_detector_0023 修復(harness→tb-fail)|
| `timeout` | 1 | **1** | 不變(gcd_0023)|
| `harness-error` | 1 | **0** ✅ | fsm_seq_detector_0023 修復(TB shim)|
| 合計 | 209 | **208** | overall 交集 202 題零差(全 FAIL 維持)|

## SL2 測量面變更(2026-12-14;209 → 208)

**新拒 7**(轉錄自檢抓出,歸類細節見 [cvdp-plan-v1.md](cvdp-plan-v1.md) §4 SL2 紀錄):
`axi_tap_0001`、`axi_tap_0009`(退化組態 `DATA_WIDTH=0`)、`fsm_seq_detector_0001`、
`manchester_enc_0005`(TB 讀 runner 私傳 env,永遠 TypeError)、`matrix_multiplier_0001`、
`matrix_multiplier_0007`、`matrix_multiplier_0010`(3 個 plusargs,永遠 KeyError)

**解鎖 6**(萃取器誤拒 bug 修復回歸):`apb_gpio_0001`、`apb_gpio_0005`、
`binary_search_tree_sorting_0001`、`binary_search_tree_sorting_0014`、
`data_serializer_0001`、`strobe_divider_0001`


## SL3 測量面變更(2026-12-14;208 → 268)

**解鎖 +60**(兩個機制,`tools/make_cvdp_taskpack.sh` 決定性轉錄;細節見
[cvdp-plan-v1.md](cvdp-plan-v1.md) §4 SL3 紀錄):

- **決定性評估器 +20**(SL3-A,`e07e854d4`;SEED=20261214 每題新建
  `random.Random`,namespace 白名單 = math.ceil/floor/log2 + int/pow/range/len +
  randint/choice/getrandbits,粗篩 `__`/`import`/`open`/`exec`/`eval`/`lambda`/
  `getattr`/`globals` + 8 位數字字面 + 多重 `**`;literal 快路徑完全不變 = 既有題
  byte-identical):
  - ambig_sweep 17 → **4**(seeded 展開 13 題;MSHR_0001/0008 ×10、
    hmac_register_0001 ×12、mem_allocator_0001 ×10、sipo_0014 ×18 組態等;
    重複組態逐次抽 = memo 鍵帶叫用序)
  - bad_params 11 → **4**(算式評估 7 題:`M = math.ceil(math.log2(N))`、
    `ADDR_WIDTH = ceil(log2(DATA_WIDTH))` 衍生 sweep tuple 鍵、
    `CODE_WIDTH = DATA_WIDTH + code_width`、`AFINITY = random.randint(0,1)` 靜態化等)
  - 維持拒收 8(白名單外,不硬湊):modified_booth_mul_0002、square_root_0003
    (迴圈建 list)、prim_max_0001(itertools.product)、word_reducer_0001(字串碼表)、
    montgomery_0001/0002(自訂 modular_inverse)、sprite_0004(自訂函式產生 dict 清單)、
    gf_multiplier_0021(if/else 兩處指派)
  - 驗證:官方 runner 原生執行對拍 20/20 參數集一致;S0 樣本 34→56;煙囪 20/20
- **cid007 synth/lint face +40**(SL3-B,`65c483a81`;官方 docker-compose 第二
  service 的轉錄,sim 面照舊 cocotb2):
  - `cid007-synth` ×16(全部併 cocotb2):判準軸逐題從官方 synth.py 代碼解析
    (`_synth_axes`,剝註解防誤判,未知形 = _FaceGap):MODE percent ×5 /
    any-pct ×10 / any ×0 / none ×1,STRICT_REGEX 正則 12 / 子串 4,ASSERT_RC ×1
    (aes_key_expansion_0001);同一份 committed synth.tcl 綜合 **before 起點快照**
    與 agent 解,比最後一個 stat 區塊 — `.env` 官方基線值綁官方 yosys 版本
    (映像佔位 `__OSS_PNR_IMAGE__` 不可考)→ 重 synth 基線 = **已記差異**
  - `cid007-lint` ×21 併 cocotb2 + **3 lint-only**(car_parking_management_0031、
    elevator_control_0033/0036,MODULE 非 test_ 前綴不可解析 = sim 面不轉錄,
    note face_only_lint):官方 `verilator --lint-only -Wall -Wno-EOFNEWLINE` +
    lint_config.vlt verbatim(verilator 版本差 = 已記差異)
  - 逐體驗證:SELFTEST 全量 268 題 reject=0(含 D3 face 隔離煙囪:ab.py 首 FAIL
    即停 → face verifier 須單獨跑到判決、不得出 HARNESS 行);40 題 stub 全 FAIL
    (tb-fail 35 / compile-error 5;隔離跑 face verifier = 39 FAIL + 1 PASS
    [gaussian_rounding_div_0022,MODE=none])
- 拒收分布(302 題面):no_tb 20、ambig_sweep 4、bad_params 4、plusargs_gap 3、
  tb_env_gap 2、multi_src_gap 1、cid007_synthlint **0** ✅

## class 分布(SL3 重判,2026-12-14;`65c483a81` 產生器 + 全量 stub 重判)

| class | SL2(208 題) | SL3(268 題) | 變化 |
|---|---|---|---|
| `validity` | 144 | **157** | +13(評估器解鎖題的 ctx0 型)|
| `compile-error` | 11 | **17** | +6(評估器 inherent 2 + face lint-hard-error 4)|
| `tb-fail` | 52 | **93** | +41(評估器解鎖題 sim 5 + face 題 36)|
| `timeout` | 1 | **1** | 不變(gcd_0023)|
| `harness-error` | 0 | **0** ✅ | 兩輪維持歸零 |
| 合計 | 208 | **268** | 兩輪 sweep 268/268 零差(`_builds/sl3-full/`,tmux + stage PATH/LD)|

**AB2 驗收(SL3)**:stub-copy 兩次 run **268/268 零差** ✅(僅 ts/wall 異;
sweep1 ≡ sweep2);分類聚合:harness-error = **0**(可計分前提成立)。

## 逐題表(stub-copy;268 題;SL3 後 `65c483a81` 兩輪零差)

| task | verdict | class | wall(s) | metrics |
|---|---|---|---|---|
| 16qam_mapper_0001 | **FAIL** | validity | 0.00 | — |
| 16qam_mapper_0006 | **FAIL** | validity | 0.00 | — |
| 32_bit_Brent_Kung_PP_adder_0001 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| 64b66b_decoder_0001 | **FAIL** | validity | 0.00 | — |
| 64b66b_decoder_0011 | **FAIL** | validity | 0.00 | — |
| 64b66b_encoder_0001 | **FAIL** | validity | 0.00 | — |
| 64b66b_encoder_0005 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| 64b66b_encoder_0009 | **FAIL** | tb-fail | 0.22 | cocotb2=FAIL |
| 64b66b_encoder_0022 | **FAIL** | tb-fail | 0.59 | cocotb2=PASS cid007-synth=FAIL |
| 8x3_priority_encoder_0001 | **FAIL** | validity | 0.00 | — |
| 8x3_priority_encoder_0013 | **FAIL** | validity | 0.00 | — |
| Attenuator_0001 | **FAIL** | validity | 0.00 | — |
| Carry_Lookahead_Adder_0001 | **FAIL** | validity | 0.00 | — |
| Carry_Lookahead_Adder_0005 | **FAIL** | tb-fail | 0.22 | cocotb2=FAIL |
| FIR_0001 | **FAIL** | validity | 0.00 | — |
| FIR_0003 | **FAIL** | validity | 0.00 | — |
| GFCM_0001 | **FAIL** | validity | 0.00 | — |
| GFCM_0003 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| IIR_filter_0019 | **FAIL** | tb-fail | 0.21 | cocotb2=PASS cid007-lint=FAIL |
| MSHR_0001 | **FAIL** | validity | 0.00 | — |
| MSHR_0008 | **FAIL** | validity | 0.00 | — |
| Serial_Line_Converter_0001 | **FAIL** | validity | 0.00 | — |
| Serial_Line_Converter_0011 | **FAIL** | tb-fail | 0.80 | cocotb2=FAIL |
| String_to_ASCII_0001 | **FAIL** | tb-fail | 0.23 | cocotb2=FAIL |
| Synchronous_Muller_C_Element_0001 | **FAIL** | validity | 0.00 | — |
| adc_data_rotate_0001 | **FAIL** | validity | 0.00 | — |
| aes_key_expansion_0001 | **FAIL** | tb-fail | 0.74 | cocotb2=PASS cid007-synth=FAIL |
| ahb_clk_counter_0001 | **FAIL** | validity | 0.00 | — |
| alphablending_0003 | **FAIL** | tb-fail | 0.49 | cocotb2=PASS cid007-lint=FAIL |
| apb_dsp_op_0002 | **FAIL** | tb-fail | 0.26 | cocotb2=FAIL |
| apb_dsp_unit_0001 | **FAIL** | validity | 0.00 | — |
| apb_gpio_0001 | **FAIL** | validity | 0.00 | — |
| apb_gpio_0005 | **FAIL** | tb-fail | 0.53 | cocotb2=FAIL |
| apb_history_shift_register_0001 | **FAIL** | validity | 0.00 | — |
| arithmetic_progression_generator_0003 | **FAIL** | validity | 0.00 | — |
| arithmetic_progression_generator_0015 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| async_filo_0001 | **FAIL** | validity | 0.00 | — |
| async_filo_0025 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| axi_alu_0001 | **FAIL** | tb-fail | 0.23 | cocotb2=FAIL |
| axi_register_0001 | **FAIL** | validity | 0.00 | — |
| axi_stream_downscale_0001 | **FAIL** | validity | 0.00 | — |
| axi_stream_upscale_0001 | **FAIL** | validity | 0.00 | — |
| axi_tap_0001 | **FAIL** | validity | 0.00 | — |
| axi_tap_0009 | **FAIL** | tb-fail | 0.39 | cocotb2=FAIL |
| axil_precision_counter_0001 | **FAIL** | validity | 0.00 | — |
| axis_joiner_0001 | **FAIL** | validity | 0.00 | — |
| axis_mux_0001 | **FAIL** | validity | 0.00 | — |
| barrel_shifter_0001 | **FAIL** | validity | 0.00 | — |
| barrel_shifter_0037 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| barrel_shifter_0054 | **FAIL** | tb-fail | 0.36 | cocotb2=FAIL |
| barrel_shifter_0058 | **FAIL** | tb-fail | 0.36 | cocotb2=FAIL |
| barrel_shifter_0064 | **FAIL** | tb-fail | 0.37 | cocotb2=FAIL |
| bcd_adder_0001 | **FAIL** | validity | 0.00 | — |
| bcd_counter_0001 | **FAIL** | validity | 0.00 | — |
| bcd_to_excess_3_0001 | **FAIL** | validity | 0.00 | — |
| bcd_to_excess_3_0008 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| binary_multiplier_0012 | **FAIL** | tb-fail | 0.66 | cocotb2=FAIL |
| binary_search_tree_sorting_0001 | **FAIL** | validity | 0.00 | — |
| binary_search_tree_sorting_0014 | **FAIL** | validity | 0.00 | — |
| binary_to_BCD_0001 | **FAIL** | validity | 0.00 | — |
| binary_to_BCD_0010 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| binary_to_BCD_0036 | **FAIL** | tb-fail | 0.21 | cocotb2=PASS cid007-lint=FAIL |
| binary_to_gray_0001 | **FAIL** | validity | 0.00 | — |
| binary_to_gray_0013 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| binary_to_one_hot_decoder_0001 | **FAIL** | validity | 0.00 | — |
| bit_synchronizer_0001 | **FAIL** | validity | 0.00 | — |
| bus_arbiter_0001 | **FAIL** | validity | 0.00 | — |
| bus_arbiter_0004 | **FAIL** | tb-fail | 0.22 | cocotb2=FAIL |
| cache_lru_0001 | **FAIL** | validity | 0.00 | — |
| cache_lru_0008 | **FAIL** | validity | 0.00 | — |
| cache_lru_0011 | **FAIL** | validity | 0.00 | — |
| cache_lru_0016 | **FAIL** | validity | 0.00 | — |
| cache_lru_0019 | **FAIL** | validity | 0.00 | — |
| cache_lru_0022 | **FAIL** | tb-fail | 0.22 | cocotb2=FAIL |
| caesar_cipher_0001 | **FAIL** | validity | 0.00 | — |
| caesar_cipher_0024 | **FAIL** | tb-fail | 0.22 | cocotb2=FAIL |
| caesar_cipher_0038 | **FAIL** | tb-fail | 0.22 | cocotb2=PASS cid007-lint=FAIL |
| car_parking_management_0031 | **FAIL** | tb-fail | 0.08 | cid007-lint=FAIL |
| cascaded_adder_0001 | **FAIL** | validity | 0.00 | — |
| cascaded_adder_0025 | **FAIL** | validity | 0.00 | — |
| cdc_pulse_synchronizer_0004 | **FAIL** | tb-fail | 0.24 | cocotb2=FAIL |
| cdc_pulse_synchronizer_0013 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| cellular_automata_0001 | **FAIL** | validity | 0.00 | — |
| cellular_automata_0017 | **FAIL** | tb-fail | 3.45 | cocotb2=PASS cid007-lint=FAIL |
| clock_divider_0003 | **FAIL** | validity | 0.00 | — |
| clock_jitter_detection_module_0003 | **FAIL** | validity | 0.00 | — |
| coffee_machine_0001 | **FAIL** | tb-fail | 0.66 | cocotb2=FAIL |
| comparator_0001 | **FAIL** | validity | 0.00 | — |
| complex_multiplier_0001 | **FAIL** | validity | 0.00 | — |
| compression_engine_0001 | **FAIL** | validity | 0.00 | — |
| concatenate_0001 | **FAIL** | validity | 0.00 | — |
| configurable_digital_low_pass_filter_0001 | **FAIL** | validity | 0.00 | — |
| configurable_digital_low_pass_filter_0004 | **FAIL** | validity | 0.00 | — |
| configurable_digital_low_pass_filter_0011 | **FAIL** | validity | 0.00 | — |
| configurable_digital_low_pass_filter_0014 | **FAIL** | validity | 0.00 | — |
| cont_adder_0006 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| cont_adder_0023 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| cont_adder_0042 | **FAIL** | tb-fail | 0.21 | cocotb2=PASS cid007-lint=FAIL |
| cont_adder_0045 | **FAIL** | tb-fail | 0.46 | cocotb2=PASS cid007-synth=FAIL |
| convolutional_encoder_0001 | **FAIL** | validity | 0.00 | — |
| convolutional_encoder_0010 | **FAIL** | validity | 0.00 | — |
| crossbar_switch_0001 | **FAIL** | validity | 0.00 | — |
| data_bus_controller_0001 | **FAIL** | validity | 0.00 | — |
| data_serializer_0001 | **FAIL** | tb-fail | 0.95 | cocotb2=FAIL |
| dbi_0001 | **FAIL** | validity | 0.00 | — |
| dbi_0008 | **FAIL** | tb-fail | 0.23 | cocotb2=FAIL |
| dbi_dec_0001 | **FAIL** | validity | 0.00 | — |
| decode_firstbit_0001 | **FAIL** | validity | 0.00 | — |
| decoder_8b10b_0001 | **FAIL** | validity | 0.00 | — |
| digital_dice_roller_0001 | **FAIL** | validity | 0.00 | — |
| digital_dice_roller_0004 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| digital_stopwatch_0001 | **FAIL** | validity | 0.00 | — |
| digital_stopwatch_0012 | **FAIL** | tb-fail | 0.52 | cocotb2=FAIL |
| dot_product_0002 | **FAIL** | validity | 0.00 | — |
| dot_product_0005 | **FAIL** | tb-fail | 0.23 | cocotb2=FAIL |
| dot_product_0012 | **FAIL** | tb-fail | 0.23 | cocotb2=PASS cid007-lint=FAIL |
| edge_detector_0001 | **FAIL** | validity | 0.00 | — |
| elastic_buffer_0001 | **FAIL** | validity | 0.00 | — |
| elastic_buffer_0005 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| elevator_control_0033 | **FAIL** | tb-fail | 0.08 | cid007-lint=FAIL |
| elevator_control_0036 | **FAIL** | tb-fail | 0.08 | cid007-lint=FAIL |
| events_to_apb_0001 | **FAIL** | validity | 0.00 | — |
| factorial_0001 | **FAIL** | validity | 0.00 | — |
| fan_controller_0001 | **FAIL** | validity | 0.00 | — |
| fan_controller_0005 | **FAIL** | tb-fail | 0.22 | cocotb2=PASS cid007-lint=FAIL |
| fan_controller_0008 | **FAIL** | tb-fail | 0.22 | cocotb2=FAIL |
| fibonacci_series_0001 | **FAIL** | validity | 0.00 | — |
| fifo_to_axis_0001 | **FAIL** | validity | 0.00 | — |
| fifo_to_axis_0005 | **FAIL** | tb-fail | 0.37 | cocotb2=FAIL |
| filo_0005 | **FAIL** | validity | 0.00 | — |
| filo_0033 | **FAIL** | tb-fail | 0.67 | cocotb2=FAIL |
| findfasterclock_0001 | **FAIL** | validity | 0.00 | — |
| flop_0001 | **FAIL** | validity | 0.00 | — |
| flop_0002 | **FAIL** | validity | 0.00 | — |
| fsm_seq_detector_0023 | **FAIL** | tb-fail | 0.23 | cocotb2=FAIL |
| galois_encryption_0001 | **FAIL** | tb-fail | 0.22 | cocotb2=FAIL |
| gaussian_rounding_div_0003 | **FAIL** | validity | 0.00 | — |
| gaussian_rounding_div_0005 | **FAIL** | validity | 0.00 | — |
| gaussian_rounding_div_0022 | **FAIL** | tb-fail | 0.22 | cocotb2=FAIL |
| gaussian_rounding_div_0023 | **FAIL** | tb-fail | 1.13 | cocotb2=PASS cid007-synth=FAIL |
| gcd_0001 | **FAIL** | validity | 0.00 | — |
| gcd_0009 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| gcd_0015 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| gcd_0023 | **FAIL** | timeout | 300.00 | cocotb2=FAIL |
| gcd_0038 | **FAIL** | tb-fail | 1.90 | cocotb2=PASS cid007-synth=FAIL |
| gcd_0040 | **FAIL** | tb-fail | 0.98 | cocotb2=PASS cid007-lint=FAIL |
| gcd_0045 | **FAIL** | tb-fail | 0.87 | cocotb2=PASS cid007-synth=FAIL |
| generic_nbit_counter_0036 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| generic_nbit_counter_0039 | **FAIL** | tb-fail | 0.22 | cocotb2=PASS cid007-synth=FAIL |
| gf_multiplier_0001 | **FAIL** | validity | 0.00 | — |
| gf_multiplier_0005 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| gf_multiplier_0013 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| gmii_axis_0001 | **FAIL** | validity | 0.00 | — |
| gray_to_binary_0001 | **FAIL** | validity | 0.00 | — |
| grayscale_image_0014 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| halfband_fir_0005 | **FAIL** | tb-fail | 0.20 | cocotb2=PASS cid007-lint=FAIL |
| hamming_code_tx_and_rx_0003 | **FAIL** | validity | 0.00 | — |
| hebbian_rule_0012 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| hebbian_rule_0017 | **FAIL** | validity | 0.00 | — |
| hill_cipher_0001 | **FAIL** | validity | 0.00 | — |
| hill_cipher_0015 | **FAIL** | tb-fail | 0.19 | cocotb2=PASS cid007-lint=FAIL |
| hmac_register_0001 | **FAIL** | validity | 0.00 | — |
| icache_controller_0001 | **FAIL** | validity | 0.00 | — |
| image_rotate_0001 | **FAIL** | validity | 0.00 | — |
| image_rotate_0014 | **FAIL** | tb-fail | 0.20 | cocotb2=PASS cid007-lint=FAIL |
| image_rotate_0015 | **FAIL** | tb-fail | 0.20 | cocotb2=FAIL |
| image_stego_0004 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| interrupt_controller_0014 | **FAIL** | validity | 0.00 | — |
| interrupt_controller_0017 | **FAIL** | validity | 0.00 | — |
| interrupt_controller_0019 | **FAIL** | validity | 0.00 | — |
| ir_receiver_0001 | **FAIL** | validity | 0.00 | — |
| ir_receiver_0005 | **FAIL** | validity | 0.00 | — |
| kogge_stone_adder_0007 | **FAIL** | tb-fail | 0.24 | cocotb2=FAIL |
| lfsr_0007 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| line_buffer_0003 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| load_store_unit_0001 | **FAIL** | validity | 0.00 | — |
| load_store_unit_0003 | **FAIL** | tb-fail | 0.20 | cocotb2=FAIL |
| load_store_unit_0009 | **FAIL** | tb-fail | 0.20 | cocotb2=FAIL |
| manchester_enc_0013 | **FAIL** | tb-fail | 0.20 | cocotb2=PASS cid007-lint=FAIL |
| mem_allocator_0001 | **FAIL** | validity | 0.00 | — |
| microcode_sequencer_0001 | **FAIL** | validity | 0.00 | — |
| modified_booth_mul_0005 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| morse_code_0001 | **FAIL** | validity | 0.00 | — |
| morse_code_0014 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| moving_average_0001 | **FAIL** | validity | 0.00 | — |
| moving_average_0005 | **FAIL** | validity | 0.00 | — |
| mux_synch_0001 | **FAIL** | validity | 0.00 | — |
| mux_synch_0011 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| nbit_swizzling_0001 | **FAIL** | validity | 0.00 | — |
| nbit_swizzling_0014 | **FAIL** | tb-fail | 0.71 | cocotb2=FAIL |
| nbit_swizzling_0020 | **FAIL** | tb-fail | 0.71 | cocotb2=FAIL |
| neuromorphic_array_0001 | **FAIL** | validity | 0.00 | — |
| one_hot_address_0001 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| packet_controller_0001 | **FAIL** | validity | 0.00 | — |
| palindrome_3b_0002 | **FAIL** | validity | 0.00 | — |
| password_generator_0001 | **FAIL** | validity | 0.00 | — |
| perceptron_0001 | **FAIL** | validity | 0.00 | — |
| perceptron_0006 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| perceptron_0013 | **FAIL** | validity | 0.00 | — |
| perf_counters_0001 | **FAIL** | validity | 0.00 | — |
| perfect_squares_0001 | **FAIL** | validity | 0.00 | — |
| ping_pong_buffer_0001 | **FAIL** | validity | 0.00 | — |
| pipeline_mac_0017 | **FAIL** | validity | 0.00 | — |
| piso_0001 | **FAIL** | validity | 0.00 | — |
| pkt_detector_0001 | **FAIL** | validity | 0.00 | — |
| prbs_gen_0003 | **FAIL** | validity | 0.00 | — |
| radix2_div_0001 | **FAIL** | tb-fail | 0.20 | cocotb2=FAIL |
| reed_solomon_encoder_and_decoder_0005 | **FAIL** | validity | 0.00 | — |
| restoring_division_0001 | **FAIL** | validity | 0.00 | — |
| reverse_bits_0001 | **FAIL** | validity | 0.00 | — |
| round_robin_arbiter_0005 | **FAIL** | tb-fail | 0.20 | cocotb2=FAIL |
| rounding_0001 | **FAIL** | validity | 0.00 | — |
| rs_232_0001 | **FAIL** | validity | 0.00 | — |
| run_length_0001 | **FAIL** | validity | 0.00 | — |
| run_length_0007 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| scrambler_0001 | **FAIL** | tb-fail | 0.33 | cocotb2=FAIL |
| scrambler_0009 | **FAIL** | tb-fail | 0.33 | cocotb2=FAIL |
| scrambler_0018 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| scrambler_0024 | **FAIL** | tb-fail | 0.38 | cocotb2=PASS cid007-synth=FAIL |
| sdram_controller_0001 | **FAIL** | validity | 0.00 | — |
| secure_ALU_0001 | **FAIL** | validity | 0.00 | — |
| secure_read_write_bus_0001 | **FAIL** | validity | 0.00 | — |
| secure_read_write_register_bank_0001 | **FAIL** | validity | 0.00 | — |
| secure_variable_timer_0001 | **FAIL** | validity | 0.00 | — |
| sequencial_binary_to_one_hot_decoder_0001 | **FAIL** | validity | 0.00 | — |
| serial_in_parallel_out_0004 | **FAIL** | validity | 0.00 | — |
| serial_in_parallel_out_0011 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| serial_in_parallel_out_0014 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| set_bit_calculator_0001 | **FAIL** | validity | 0.00 | — |
| sigma_delta_audio_0007 | **FAIL** | tb-fail | 0.19 | cocotb2=PASS cid007-lint=FAIL |
| signal_correlator_0015 | **FAIL** | tb-fail | 0.20 | cocotb2=FAIL |
| signed_adder_0001 | **FAIL** | validity | 0.00 | — |
| simple_spi_0001 | **FAIL** | validity | 0.00 | — |
| single_number_0001 | **FAIL** | validity | 0.00 | — |
| skid_buffer_0001 | **FAIL** | validity | 0.00 | — |
| sorter_0001 | **FAIL** | validity | 0.00 | — |
| sorter_0003 | **FAIL** | tb-fail | 2.17 | cocotb2=FAIL |
| sorter_0009 | **FAIL** | validity | 0.00 | — |
| sorter_0031 | **FAIL** | validity | 0.00 | — |
| sorter_0051 | **FAIL** | tb-fail | 3.04 | cocotb2=PASS cid007-synth=FAIL |
| sorter_0057 | **FAIL** | tb-fail | 2.33 | cocotb2=FAIL |
| sorter_0059 | **FAIL** | tb-fail | 2.28 | cocotb2=PASS cid007-synth=FAIL |
| sound_generator_0001 | **FAIL** | validity | 0.00 | — |
| sprite_0010 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| static_branch_predict_0001 | **FAIL** | validity | 0.00 | — |
| static_branch_predict_0009 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| static_branch_predict_0013 | **FAIL** | validity | 0.00 | — |
| static_branch_predict_0014 | **FAIL** | validity | 0.00 | — |
| strobe_divider_0001 | **FAIL** | validity | 0.00 | — |
| swizzler_0009 | **FAIL** | tb-fail | 0.20 | cocotb2=FAIL |
| swizzler_0014 | **FAIL** | tb-fail | 0.20 | cocotb2=FAIL |
| sync_lifo_0001 | **FAIL** | validity | 0.00 | — |
| sync_lifo_0010 | **FAIL** | tb-fail | 0.71 | cocotb2=FAIL |
| sync_serial_communication_0001 | **FAIL** | validity | 0.00 | — |
| sync_serial_communication_0014 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| sync_serial_communication_0052 | **FAIL** | tb-fail | 0.46 | cocotb2=PASS cid007-synth=FAIL |
| thermostat_0001 | **FAIL** | validity | 0.00 | — |
| ttc_lite_0001 | **FAIL** | validity | 0.00 | — |
| vending_machine_0001 | **FAIL** | validity | 0.00 | — |
| vga_controller_0001 | **FAIL** | validity | 0.00 | — |
| vga_controller_0006 | **FAIL** | validity | 0.00 | — |
| vga_controller_0026 | **FAIL** | tb-fail | 8.09 | cocotb2=PASS cid007-synth=FAIL |
| virtual2physical_tlb_0001 | **FAIL** | validity | 0.00 | — |
| wb2ahb_0001 | **FAIL** | validity | 0.00 | — |
| word_change_detector_0001 | **FAIL** | validity | 0.00 | — |
| word_reducer_0008 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| write_buffer_merge_0001 | **FAIL** | validity | 0.00 | — |
| write_through_data_direct_mapped_cache_0012 | **FAIL** | tb-fail | 0.20 | cocotb2=PASS cid007-lint=FAIL |

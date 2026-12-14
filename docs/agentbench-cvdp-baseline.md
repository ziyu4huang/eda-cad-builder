# agentbench CVDP baseline 分數檔(AB2 驗收;**SL2 後測量面 = 208 題**,209 → 208 見下方拒收/解鎖節)

> 2026-12-13;toolchain git `25c19ba70874c1cb3ca30541552a991075d98a1f`。**agent = `stub-copy`**(決定性 stub:
> `mkdir -p solution; cp public/src/*.sv solution/` — ctx 題複製原始未修檔,
> ctx0 題無產物)— 這是 **harness 重現性基線,不是能力宣稱**;真 agent run =
> `agentbench run --cmd <agent>`(runner 端,不入 repo)。
> 驗收(ledger §6 基線定義 3):**兩次 run 零差** = sweep1 ≡ sweep2,
> 209/209 逐題 overall/metrics/validity 完全一致(result.json 僅 ts/wall 異)。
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

## 逐題表(stub-copy;208 題;SL2 後 `39ea17a6f` 兩輪零差)

| task | verdict | class | wall(s) | metrics |
|---|---|---|---|---|
| 16qam_mapper_0001 | **FAIL** | validity | 0.0 | — |
| 16qam_mapper_0006 | **FAIL** | validity | 0.0 | — |
| 32_bit_Brent_Kung_PP_adder_0001 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| 64b66b_decoder_0001 | **FAIL** | validity | 0.0 | — |
| 64b66b_decoder_0011 | **FAIL** | validity | 0.0 | — |
| 64b66b_encoder_0001 | **FAIL** | validity | 0.0 | — |
| 64b66b_encoder_0005 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| 64b66b_encoder_0009 | **FAIL** | tb-fail | 0.22 | cocotb2=FAIL |
| 8x3_priority_encoder_0001 | **FAIL** | validity | 0.0 | — |
| Attenuator_0001 | **FAIL** | validity | 0.0 | — |
| Carry_Lookahead_Adder_0001 | **FAIL** | validity | 0.0 | — |
| Carry_Lookahead_Adder_0005 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| FIR_0001 | **FAIL** | validity | 0.0 | — |
| FIR_0003 | **FAIL** | validity | 0.0 | — |
| GFCM_0001 | **FAIL** | validity | 0.0 | — |
| GFCM_0003 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| Serial_Line_Converter_0001 | **FAIL** | validity | 0.0 | — |
| Serial_Line_Converter_0011 | **FAIL** | tb-fail | 0.77 | cocotb2=FAIL |
| String_to_ASCII_0001 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| Synchronous_Muller_C_Element_0001 | **FAIL** | validity | 0.0 | — |
| adc_data_rotate_0001 | **FAIL** | validity | 0.0 | — |
| ahb_clk_counter_0001 | **FAIL** | validity | 0.0 | — |
| apb_dsp_op_0002 | **FAIL** | tb-fail | 0.24 | cocotb2=FAIL |
| apb_dsp_unit_0001 | **FAIL** | validity | 0.0 | — |
| apb_gpio_0001 | **FAIL** | validity | 0.0 | — |
| apb_gpio_0005 | **FAIL** | tb-fail | 0.49 | cocotb2=FAIL |
| apb_history_shift_register_0001 | **FAIL** | validity | 0.0 | — |
| async_filo_0001 | **FAIL** | validity | 0.0 | — |
| axi_alu_0001 | **FAIL** | tb-fail | 0.22 | cocotb2=FAIL |
| axi_register_0001 | **FAIL** | validity | 0.0 | — |
| axi_stream_downscale_0001 | **FAIL** | validity | 0.0 | — |
| axi_stream_upscale_0001 | **FAIL** | validity | 0.0 | — |
| axil_precision_counter_0001 | **FAIL** | validity | 0.0 | — |
| axis_joiner_0001 | **FAIL** | validity | 0.0 | — |
| axis_mux_0001 | **FAIL** | validity | 0.0 | — |
| barrel_shifter_0001 | **FAIL** | validity | 0.0 | — |
| barrel_shifter_0037 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| barrel_shifter_0054 | **FAIL** | tb-fail | 0.35 | cocotb2=FAIL |
| barrel_shifter_0058 | **FAIL** | tb-fail | 0.35 | cocotb2=FAIL |
| barrel_shifter_0064 | **FAIL** | tb-fail | 0.37 | cocotb2=FAIL |
| bcd_adder_0001 | **FAIL** | validity | 0.0 | — |
| bcd_counter_0001 | **FAIL** | validity | 0.0 | — |
| bcd_to_excess_3_0001 | **FAIL** | validity | 0.0 | — |
| bcd_to_excess_3_0008 | **FAIL** | tb-fail | 0.23 | cocotb2=FAIL |
| binary_search_tree_sorting_0001 | **FAIL** | validity | 0.0 | — |
| binary_search_tree_sorting_0014 | **FAIL** | validity | 0.0 | — |
| binary_to_BCD_0001 | **FAIL** | validity | 0.0 | — |
| binary_to_BCD_0010 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| binary_to_gray_0001 | **FAIL** | validity | 0.0 | — |
| binary_to_one_hot_decoder_0001 | **FAIL** | validity | 0.0 | — |
| bit_synchronizer_0001 | **FAIL** | validity | 0.0 | — |
| bus_arbiter_0001 | **FAIL** | validity | 0.0 | — |
| bus_arbiter_0004 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| cache_lru_0001 | **FAIL** | validity | 0.0 | — |
| cache_lru_0008 | **FAIL** | validity | 0.0 | — |
| cache_lru_0011 | **FAIL** | validity | 0.0 | — |
| cache_lru_0016 | **FAIL** | validity | 0.0 | — |
| cache_lru_0019 | **FAIL** | validity | 0.0 | — |
| cache_lru_0022 | **FAIL** | tb-fail | 0.21 | cocotb2=FAIL |
| caesar_cipher_0001 | **FAIL** | validity | 0.0 | — |
| cdc_pulse_synchronizer_0004 | **FAIL** | tb-fail | 0.23 | cocotb2=FAIL |
| cdc_pulse_synchronizer_0013 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| cellular_automata_0001 | **FAIL** | validity | 0.0 | — |
| clock_divider_0003 | **FAIL** | validity | 0.0 | — |
| clock_jitter_detection_module_0003 | **FAIL** | validity | 0.0 | — |
| coffee_machine_0001 | **FAIL** | tb-fail | 0.64 | cocotb2=FAIL |
| comparator_0001 | **FAIL** | validity | 0.0 | — |
| complex_multiplier_0001 | **FAIL** | validity | 0.0 | — |
| compression_engine_0001 | **FAIL** | validity | 0.0 | — |
| concatenate_0001 | **FAIL** | validity | 0.0 | — |
| configurable_digital_low_pass_filter_0001 | **FAIL** | validity | 0.0 | — |
| configurable_digital_low_pass_filter_0004 | **FAIL** | validity | 0.0 | — |
| configurable_digital_low_pass_filter_0011 | **FAIL** | validity | 0.0 | — |
| configurable_digital_low_pass_filter_0014 | **FAIL** | validity | 0.0 | — |
| cont_adder_0006 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| cont_adder_0023 | **FAIL** | compile-error | 0.08 | cocotb2=FAIL |
| convolutional_encoder_0001 | **FAIL** | validity | 0.0 | — |
| convolutional_encoder_0010 | **FAIL** | validity | 0.0 | — |
| data_serializer_0001 | **FAIL** | tb-fail | 0.99 | cocotb2=FAIL |
| dbi_0001 | **FAIL** | validity | 0.0 | — |
| dbi_0008 | **FAIL** | tb-fail | 0.38 | cocotb2=FAIL |
| dbi_dec_0001 | **FAIL** | validity | 0.0 | — |
| decode_firstbit_0001 | **FAIL** | validity | 0.0 | — |
| decoder_8b10b_0001 | **FAIL** | validity | 0.0 | — |
| digital_dice_roller_0001 | **FAIL** | validity | 0.0 | — |
| digital_dice_roller_0004 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| digital_stopwatch_0001 | **FAIL** | validity | 0.0 | — |
| digital_stopwatch_0012 | **FAIL** | tb-fail | 0.46 | cocotb2=FAIL |
| dot_product_0002 | **FAIL** | validity | 0.0 | — |
| dot_product_0005 | **FAIL** | tb-fail | 0.2 | cocotb2=FAIL |
| edge_detector_0001 | **FAIL** | validity | 0.0 | — |
| elastic_buffer_0001 | **FAIL** | validity | 0.0 | — |
| events_to_apb_0001 | **FAIL** | validity | 0.0 | — |
| factorial_0001 | **FAIL** | validity | 0.0 | — |
| fan_controller_0001 | **FAIL** | validity | 0.0 | — |
| fibonacci_series_0001 | **FAIL** | validity | 0.0 | — |
| fifo_to_axis_0001 | **FAIL** | validity | 0.0 | — |
| fifo_to_axis_0005 | **FAIL** | tb-fail | 0.32 | cocotb2=FAIL |
| filo_0005 | **FAIL** | validity | 0.0 | — |
| filo_0033 | **FAIL** | tb-fail | 0.57 | cocotb2=FAIL |
| findfasterclock_0001 | **FAIL** | validity | 0.0 | — |
| flop_0001 | **FAIL** | validity | 0.0 | — |
| flop_0002 | **FAIL** | validity | 0.0 | — |
| fsm_seq_detector_0023 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| galois_encryption_0001 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| gaussian_rounding_div_0003 | **FAIL** | validity | 0.0 | — |
| gaussian_rounding_div_0005 | **FAIL** | validity | 0.0 | — |
| gcd_0001 | **FAIL** | validity | 0.0 | — |
| gcd_0009 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| gcd_0015 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| gcd_0023 | **FAIL** | timeout | 300.0 | cocotb2=FAIL |
| generic_nbit_counter_0036 | **FAIL** | tb-fail | 0.2 | cocotb2=FAIL |
| gf_multiplier_0001 | **FAIL** | validity | 0.0 | — |
| gf_multiplier_0005 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| gf_multiplier_0013 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| gmii_axis_0001 | **FAIL** | validity | 0.0 | — |
| gray_to_binary_0001 | **FAIL** | validity | 0.0 | — |
| grayscale_image_0014 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| hamming_code_tx_and_rx_0003 | **FAIL** | validity | 0.0 | — |
| hebbian_rule_0012 | **FAIL** | tb-fail | 0.2 | cocotb2=FAIL |
| hebbian_rule_0017 | **FAIL** | validity | 0.0 | — |
| hill_cipher_0001 | **FAIL** | validity | 0.0 | — |
| icache_controller_0001 | **FAIL** | validity | 0.0 | — |
| image_rotate_0001 | **FAIL** | validity | 0.0 | — |
| image_stego_0004 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| interrupt_controller_0014 | **FAIL** | validity | 0.0 | — |
| interrupt_controller_0017 | **FAIL** | validity | 0.0 | — |
| interrupt_controller_0019 | **FAIL** | validity | 0.0 | — |
| ir_receiver_0001 | **FAIL** | validity | 0.0 | — |
| ir_receiver_0005 | **FAIL** | validity | 0.0 | — |
| kogge_stone_adder_0007 | **FAIL** | tb-fail | 0.23 | cocotb2=FAIL |
| lfsr_0007 | **FAIL** | tb-fail | 0.2 | cocotb2=FAIL |
| line_buffer_0003 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| load_store_unit_0001 | **FAIL** | validity | 0.0 | — |
| load_store_unit_0003 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| load_store_unit_0009 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| microcode_sequencer_0001 | **FAIL** | validity | 0.0 | — |
| modified_booth_mul_0005 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| morse_code_0001 | **FAIL** | validity | 0.0 | — |
| morse_code_0014 | **FAIL** | tb-fail | 0.18 | cocotb2=FAIL |
| moving_average_0001 | **FAIL** | validity | 0.0 | — |
| moving_average_0005 | **FAIL** | validity | 0.0 | — |
| mux_synch_0001 | **FAIL** | validity | 0.0 | — |
| mux_synch_0011 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| nbit_swizzling_0001 | **FAIL** | validity | 0.0 | — |
| nbit_swizzling_0014 | **FAIL** | tb-fail | 0.69 | cocotb2=FAIL |
| nbit_swizzling_0020 | **FAIL** | tb-fail | 0.69 | cocotb2=FAIL |
| neuromorphic_array_0001 | **FAIL** | validity | 0.0 | — |
| packet_controller_0001 | **FAIL** | validity | 0.0 | — |
| palindrome_3b_0002 | **FAIL** | validity | 0.0 | — |
| password_generator_0001 | **FAIL** | validity | 0.0 | — |
| perceptron_0001 | **FAIL** | validity | 0.0 | — |
| perceptron_0006 | **FAIL** | tb-fail | 0.2 | cocotb2=FAIL |
| perceptron_0013 | **FAIL** | validity | 0.0 | — |
| perf_counters_0001 | **FAIL** | validity | 0.0 | — |
| perfect_squares_0001 | **FAIL** | validity | 0.0 | — |
| ping_pong_buffer_0001 | **FAIL** | validity | 0.0 | — |
| piso_0001 | **FAIL** | validity | 0.0 | — |
| pkt_detector_0001 | **FAIL** | validity | 0.0 | — |
| prbs_gen_0003 | **FAIL** | validity | 0.0 | — |
| radix2_div_0001 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| reed_solomon_encoder_and_decoder_0005 | **FAIL** | validity | 0.0 | — |
| restoring_division_0001 | **FAIL** | validity | 0.0 | — |
| reverse_bits_0001 | **FAIL** | validity | 0.0 | — |
| round_robin_arbiter_0005 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| rounding_0001 | **FAIL** | validity | 0.0 | — |
| rs_232_0001 | **FAIL** | validity | 0.0 | — |
| run_length_0001 | **FAIL** | validity | 0.0 | — |
| run_length_0007 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| scrambler_0001 | **FAIL** | tb-fail | 0.32 | cocotb2=FAIL |
| scrambler_0009 | **FAIL** | tb-fail | 0.32 | cocotb2=FAIL |
| sdram_controller_0001 | **FAIL** | validity | 0.0 | — |
| secure_ALU_0001 | **FAIL** | validity | 0.0 | — |
| secure_read_write_bus_0001 | **FAIL** | validity | 0.0 | — |
| secure_read_write_register_bank_0001 | **FAIL** | validity | 0.0 | — |
| secure_variable_timer_0001 | **FAIL** | validity | 0.0 | — |
| sequencial_binary_to_one_hot_decoder_0001 | **FAIL** | validity | 0.0 | — |
| serial_in_parallel_out_0004 | **FAIL** | validity | 0.0 | — |
| set_bit_calculator_0001 | **FAIL** | validity | 0.0 | — |
| signal_correlator_0015 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| signed_adder_0001 | **FAIL** | validity | 0.0 | — |
| simple_spi_0001 | **FAIL** | validity | 0.0 | — |
| single_number_0001 | **FAIL** | validity | 0.0 | — |
| skid_buffer_0001 | **FAIL** | validity | 0.0 | — |
| sorter_0001 | **FAIL** | validity | 0.0 | — |
| sorter_0003 | **FAIL** | tb-fail | 2.12 | cocotb2=FAIL |
| sorter_0009 | **FAIL** | validity | 0.0 | — |
| sorter_0031 | **FAIL** | validity | 0.0 | — |
| sound_generator_0001 | **FAIL** | validity | 0.0 | — |
| static_branch_predict_0001 | **FAIL** | validity | 0.0 | — |
| static_branch_predict_0009 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| static_branch_predict_0013 | **FAIL** | validity | 0.0 | — |
| static_branch_predict_0014 | **FAIL** | validity | 0.0 | — |
| strobe_divider_0001 | **FAIL** | validity | 0.0 | — |
| swizzler_0009 | **FAIL** | tb-fail | 0.2 | cocotb2=FAIL |
| swizzler_0014 | **FAIL** | tb-fail | 0.2 | cocotb2=FAIL |
| sync_serial_communication_0001 | **FAIL** | validity | 0.0 | — |
| sync_serial_communication_0014 | **FAIL** | tb-fail | 0.19 | cocotb2=FAIL |
| thermostat_0001 | **FAIL** | validity | 0.0 | — |
| ttc_lite_0001 | **FAIL** | validity | 0.0 | — |
| vending_machine_0001 | **FAIL** | validity | 0.0 | — |
| vga_controller_0001 | **FAIL** | validity | 0.0 | — |
| vga_controller_0006 | **FAIL** | validity | 0.0 | — |
| virtual2physical_tlb_0001 | **FAIL** | validity | 0.0 | — |
| wb2ahb_0001 | **FAIL** | validity | 0.0 | — |
| word_change_detector_0001 | **FAIL** | validity | 0.0 | — |
| word_reducer_0008 | **FAIL** | compile-error | 0.07 | cocotb2=FAIL |
| write_buffer_merge_0001 | **FAIL** | validity | 0.0 | — |

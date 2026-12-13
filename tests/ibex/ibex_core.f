# tests/ibex/ibex_core.f — Ibex core(RV32IMC,參數預設)的離線 lint/模擬檔案清單
# 路徑相對 repo 根;對應上游 ibex_core.core 的 files + 其 prim 依賴
# (lowrisc:prim:{assert,clock_gating,lfsr,mubi} + prim_cipher_pkg/prim_ram_1p_pkg
#  + dv_fcov_macros)
# 取代 Bender/FuseSoC 的檔案解析 — 離線機只讀這份清單,不需要 python 套件
# ⚠️ 順序有意義:package(ibex_pkg、prim_*_pkg)必須排在使用者之前
# include 目錄(-I):vendor/src/ibex/rtl、…/lowrisc_ip/ip/prim/rtl、
#   …/ip/prim_generic/rtl、…/lowrisc_ip/dv/sva
# ⚠️ 模擬只有 Verilator 吃得下;綜合走 yosys read_slang(v0.71 內建 sv-elab,
#    docs/sv-frontend.md)。0.44 時代「yosys/iverilog 內建 SV 前端不吃套件限定
#    型別」的舊註記已隨升級消解 — prim_ram_1p_pkg.sv 為 slang 而列(它對所有
#    輸入檔嚴查 package;Verilator 因 TB 不例化 prim_generic_ram_1p 而放行)
vendor/src/ibex/rtl/ibex_pkg.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim/rtl/prim_mubi_pkg.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim/rtl/prim_cipher_pkg.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim/rtl/prim_ram_1p_pkg.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim/rtl/prim_assert.sv
vendor/src/ibex/rtl/ibex_alu.sv
vendor/src/ibex/rtl/ibex_branch_predict.sv
vendor/src/ibex/rtl/ibex_compressed_decoder.sv
vendor/src/ibex/rtl/ibex_controller.sv
vendor/src/ibex/rtl/ibex_core.sv
vendor/src/ibex/rtl/ibex_counter.sv
vendor/src/ibex/rtl/ibex_cs_registers.sv
vendor/src/ibex/rtl/ibex_csr.sv
vendor/src/ibex/rtl/ibex_decoder.sv
vendor/src/ibex/rtl/ibex_dummy_instr.sv
vendor/src/ibex/rtl/ibex_ex_block.sv
vendor/src/ibex/rtl/ibex_fetch_fifo.sv
vendor/src/ibex/rtl/ibex_icache.sv
vendor/src/ibex/rtl/ibex_id_stage.sv
vendor/src/ibex/rtl/ibex_if_stage.sv
vendor/src/ibex/rtl/ibex_load_store_unit.sv
vendor/src/ibex/rtl/ibex_multdiv_fast.sv
vendor/src/ibex/rtl/ibex_multdiv_slow.sv
vendor/src/ibex/rtl/ibex_pmp.sv
vendor/src/ibex/rtl/ibex_prefetch_buffer.sv
vendor/src/ibex/rtl/ibex_register_file_ff.sv
vendor/src/ibex/rtl/ibex_wb_stage.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim_generic/rtl/prim_generic_and2.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim_generic/rtl/prim_generic_buf.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim_generic/rtl/prim_generic_clock_buf.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim_generic/rtl/prim_generic_clock_gating.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim_generic/rtl/prim_generic_clock_mux2.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim_generic/rtl/prim_generic_flop.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim_generic/rtl/prim_generic_ram_1p.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim_generic/rtl/prim_generic_xnor2.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim_generic/rtl/prim_generic_xor2.sv
vendor/src/ibex/vendor/lowrisc_ip/ip/prim/rtl/prim_lfsr.sv

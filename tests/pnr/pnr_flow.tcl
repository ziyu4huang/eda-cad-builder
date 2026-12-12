# OpenROAD P&R e2e flow(asap7,RVT SS corner)
# 由 tools/verify.sh 生成執行個體時以環境變數帶入:
#   WORK_DIR     — 產物輸出目錄(netlist/def/drc/report)
#   REPO_ROOT    — repo 根(fixture 路徑錨點)
# 命令序列比照 ORFS flow/scripts(global_place→cts→route),setRC 抄 ORFS
# asap7 setRC.tcl;最小化:無 tapcell/PDN/repair_timing——煙囪目標是
# floorplan→place→CTS→GRT→DRT 全鏈可跑通、DRT 零 violation。
read_lef $env(REPO_ROOT)/tests/pnr/asap7_tech_1x_201209.lef
read_lef $env(REPO_ROOT)/tests/pnr/asap7sc7p5t_28_R_1x_220121a.lef
read_liberty $env(REPO_ROOT)/tests/pnr/asap7_pnr_cells_ss.lib
read_liberty $env(REPO_ROOT)/tests/pnr/asap7_pnr_seq_ss.lib
read_verilog $env(WORK_DIR)/pnr_netlist.v
link_design top

# asap7 lib 的 time_unit 是 1ps → OpenSTA user units 跟著是 ps:
# period 1000 = 1ns,input/output delay 150 = 150ps(單位錯會得 -525ns slack)
create_clock -name clk -period 1000.0 {clk}
set_input_delay -clock clk 150 {din}
set_output_delay -clock clk 150 {dout}

# tech LEF 無 TRACKS 定義;M2 的 OFFSET -0.27 會讓 OpenROAD make_tracks 報錯,
# 改逐層顯式給 pitch(offset 0):VERTICAL 層給 x_pitch,HORIZONTAL 層給 y_pitch
initialize_floorplan -utilization 45 -aspect_ratio 1.0 -core_space 2.0 \
    -site asap7sc7p5t
make_tracks M1 -x_offset 0 -y_offset 0 -x_pitch 0.036
make_tracks M2 -x_offset 0 -y_offset 0 -y_pitch 0.045
make_tracks M3 -x_offset 0 -y_offset 0 -x_pitch 0.036
make_tracks M4 -x_offset 0 -y_offset 0 -y_pitch 0.048
make_tracks M5 -x_offset 0 -y_offset 0 -x_pitch 0.048
make_tracks M6 -x_offset 0 -y_offset 0 -y_pitch 0.064
make_tracks M7 -x_offset 0 -y_offset 0 -x_pitch 0.064
make_tracks M8 -x_offset 0 -y_offset 0 -y_pitch 0.08
make_tracks M9 -x_offset 0 -y_offset 0 -x_pitch 0.08

# ---- setRC(ORFS asap7 setRC.tcl 的 layer/via RC)--------------------------
set_layer_rc -layer M1 -resistance 7.04175E-02 -capacitance 1e-10
set_layer_rc -layer M2 -resistance 2.97127E-02 -capacitance 1.74942E-01
set_layer_rc -layer M3 -resistance 3.12870E-02 -capacitance 1.55554E-01
set_layer_rc -layer M4 -resistance 1.80365E-02 -capacitance 1.78475E-01
set_layer_rc -layer M5 -resistance 1.89935E-02 -capacitance 1.64264E-01
set_layer_rc -layer M6 -resistance 1.18796E-02 -capacitance 1.87426E-01
set_layer_rc -layer M7 -resistance 1.25096E-02 -capacitance 1.62979E-01
set_layer_rc -layer M8 -resistance 8.44765E-03 -capacitance 1.03962E-01
set_layer_rc -layer M9 -resistance 8.89556E-03 -capacitance 9.28446E-02
set_wire_rc -signal -resistance 2.65684E-02 -capacitance 1.65790E-01
set_wire_rc -clock -resistance 2.14161E-02 -capacitance 1.45426E-01
set_layer_rc -via V1 -resistance 1.72E-02
set_layer_rc -via V2 -resistance 1.72E-02
set_layer_rc -via V3 -resistance 1.72E-02
set_layer_rc -via V4 -resistance 1.18E-02
set_layer_rc -via V5 -resistance 1.18E-02
set_layer_rc -via V6 -resistance 8.20E-03
set_layer_rc -via V7 -resistance 8.20E-03
set_layer_rc -via V8 -resistance 6.30E-03
set_layer_rc -via V9 -resistance 6.30E-03

# ---- placement -------------------------------------------------------------
set_routing_layers -signal M2-M7 -clock M4-M7
place_pins -hor_layers M4 -ver_layers M5
global_placement -density 0.55
detailed_placement

# ---- CTS -------------------------------------------------------------------
clock_tree_synthesis -root_buf BUFx2_ASAP7_75t_R \
    -buf_list {BUFx2_ASAP7_75t_R BUFx4_ASAP7_75t_R} -sink_clustering_enable
set_propagated_clock [all_clocks]
detailed_placement
estimate_parasitics -placement

# ---- routing ---------------------------------------------------------------
global_route -congestion_iterations 30
estimate_parasitics -global_routing
detailed_route -output_drc $env(WORK_DIR)/pnr_drc.rpt -verbose 0

# ---- 產物與報告 -------------------------------------------------------------
write_def $env(WORK_DIR)/pnr_out.def
report_checks -path_delay max
report_design_area

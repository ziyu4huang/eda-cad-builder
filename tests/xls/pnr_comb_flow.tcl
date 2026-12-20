# OpenROAD P&R e2e — 組合邏輯設計(asap7 RVT SS corner)
# 與 tests/serv/pnr_serv_flow.tcl 同構,差異:無 clock(純組合)→ 無 CTS/SDC 時序。
# 由 tools/xls2gds.sh 帶 env:WORK_DIR / REPO_ROOT / NETLIST / TOP / DRC_RPT / DEF_OUT。
read_lef $env(REPO_ROOT)/tests/pnr/asap7_tech_1x_201209.lef
read_lef $env(REPO_ROOT)/tests/pnr/asap7sc7p5t_28_R_1x_220121a.lef
read_liberty $env(REPO_ROOT)/tests/pnr/asap7_pnr_cells_ss.lib
read_liberty $env(REPO_ROOT)/tests/pnr/asap7_pnr_seq_ss.lib
read_verilog $env(NETLIST)
link_design $env(TOP)

# tech LEF 無 TRACKS;逐層顯式 pitch(offset 0)— 同 pnr_flow.tcl 修法
initialize_floorplan -utilization 35 -aspect_ratio 1.0 -core_space 2.0 \
    -site asap7sc7p5t
make_tracks M1 -x_offset 0 -y_offset 0 -x_pitch 0.036
make_tracks M2 -x_offset 0 -y_offset 0 -y_pitch 0.045
make_tracks M3 -x_offset 0 -y_offset 0 -x_pitch 0.036
make_tracks M4 -x_offset 0 -y_offset 0 -y_pitch 0.048
make_tracks M5 -x_offset 0 -y_offset 0 -x_pitch 0.048
make_tracks M6 -x_offset 0 -y_offset 0 -y_pitch 0.064
make_tracks M7 -x_offset 0 -y_offset 0 -x_pitch 0.064
make_tracks M8 -x_offset 0 -y_offset 0 -x_pitch 0.08
make_tracks M9 -x_offset 0 -y_offset 0 -y_pitch 0.08

set_routing_layers -signal M2-M7
place_pins -hor_layers M4 -ver_layers M5
global_placement -density 0.55
detailed_placement

# ---- routing(組合邏輯:無 CTS;無 clock net)------------------------------
global_route -congestion_iterations 30
detailed_route -output_drc $env(DRC_RPT) -verbose 0

# ---- 產物 -------------------------------------------------------------------
write_def $env(DEF_OUT)
report_design_area

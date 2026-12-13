# tests/orfs/ibex/constraint.sdc — sky130hd/ibex 時序約束
# 內容 = upstream 26Q4 designs/sky130hd/ibex/constraint.sdc(port 名 clk_i 對 Ibex v2.1.0
# ibex_core 同名;sky130hd 的 lat 值照 upstream 量級)
current_design ibex_core

set clk_name core_clock
set clk_port_name clk_i
set clk_period 8.0
set clk_io_pct 0.2

set clk_port [get_ports $clk_port_name]

create_clock -name $clk_name -period $clk_period $clk_port
set clk_io_name vclk_$clk_name
create_clock -name $clk_io_name -period $clk_period
set_clock_latency 1.095 [get_clocks $clk_name]
set_clock_latency 1.095 [get_clocks $clk_io_name]

set non_clock_inputs [all_inputs -no_clocks]

set_input_delay [expr $clk_period * $clk_io_pct] -clock $clk_io_name $non_clock_inputs
set_output_delay [expr $clk_period * $clk_io_pct] -clock $clk_io_name [all_outputs]

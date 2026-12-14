// SL1 chaos fixture:最小合法 DUT(供 hang-vvp TB 實例化)
`timescale 1ns/1ps
`default_nettype none
module sl1_hang_dut(output wire y);
    assign y = 1'b0;
endmodule

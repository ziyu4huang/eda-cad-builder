// SL1 chaos fixture:sigpipe-log 最小 DUT(y = a + 1)
`timescale 1ns/1ps
`default_nettype none
module sl1_sigpipe_dut(
    input  wire [7:0] a,
    output wire [7:0] y
);
    assign y = a + 8'd1;
endmodule

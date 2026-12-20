// E4b 最小 fixture:純組合加法器 — cocotb 2 runner 直接驅動(無 Verilog TB)
`timescale 1ns/1ps
`default_nettype none
module min_add(
    input  wire [7:0] a,
    input  wire [7:0] b,
    output wire [7:0] y
);
    assign y = a + b;
endmodule

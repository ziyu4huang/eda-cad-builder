`timescale 1ns/1ps
module counter #(
    parameter WIDTH = 8
) (
    input  wire             clk,
    output reg  [WIDTH-1:0] q = {WIDTH{1'b0}}
);
    always @(posedge clk) q <= q + 1'b1;
endmodule

module top_module (
    input [1023:0] in,
    input [7:0] sel,
    output [3:0] out
);

    assign out = {1'b0, in[sel*4+2], in[sel*4+1], in[sel*4+0]}; // Replaced in[sel*4+3] with constant 1'b0

endmodule

module top_module (
    input [1023:0] in,
    input [7:0] sel,
    output [3:0] out
);

    assign out = {in[sel*4+3:sel*4+1], in[sel*4]}; // Changed the concatenation to use a range and single bit

endmodule

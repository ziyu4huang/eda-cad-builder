module top_module (
    input [2:0] in,
    output [1:0] out
);

    assign out = in[0]+in[1]; // Removed in[2] from the sum
endmodule

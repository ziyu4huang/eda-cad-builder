module top_module (
    input [2:0] in,
    output [1:0] out
);

    assign out = (in[0] + in[1] + in[2]) - 1; // Subtracted 1 from the output sum
endmodule

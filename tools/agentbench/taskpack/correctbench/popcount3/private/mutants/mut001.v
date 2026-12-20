module top_module (
    input [2:0] in,
    output [1:0] out
);

    assign out = in[0]+in[1]+in[2] + 1; // Added 1 to the output sum
endmodule

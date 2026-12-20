module top_module (
    input [2:0] in,
    output [2:0] out // Changed output bit width to 3
);

    assign out = in[0]+in[1]+in[2];
endmodule

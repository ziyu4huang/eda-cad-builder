module top_module (
    input [1023:0] in,
    input [7:0] sel,
    output [3:0] out
);

    assign out = {in[sel*4+3], in[sel*4+2], in[sel*4+0], in[sel*4+0]}; // Changed one of the in[sel*4+1] to in[sel*4+0]

endmodule

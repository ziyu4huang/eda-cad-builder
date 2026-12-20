module top_module (
    input [1023:0] in,
    input [7:0] sel,
    output [3:0] out
);

    assign out = {in[sel*5+3], in[sel*5+2], in[sel*5+1], in[sel*5+0]}; // Changed multiplier from *4 to *5

endmodule

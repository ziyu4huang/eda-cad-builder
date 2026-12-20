module top_module (
    input [31:0] in,
    output [31:0] out
);

    assign out = {in[7:0], in[15:8], in[22:16], in[31:24]}; // Shortened the third byte by one bit
    
endmodule

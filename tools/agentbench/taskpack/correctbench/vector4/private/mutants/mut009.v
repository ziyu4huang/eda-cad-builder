module top_module (
    input [7:0] in,
    output [31:0] out
);

    assign out = { {24{in[7]}}, in[6:0], in[7] }; // Moved bit 7 to the end of 'in'

endmodule

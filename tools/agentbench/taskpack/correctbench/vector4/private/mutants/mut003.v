module top_module (
    input [7:0] in,
    output [31:0] out
);

    assign out = { {24{in[6]}}, in }; // Replicating bit 6 instead of bit 7

endmodule

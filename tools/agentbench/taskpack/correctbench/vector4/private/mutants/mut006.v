module top_module (
    input [7:0] in,
    output [31:0] out
);

    assign out = { {22{in[7]}}, in }; // Changed number of replicated bits from 24 to 22

endmodule

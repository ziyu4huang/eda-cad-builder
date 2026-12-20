module top_module (
    input [7:0] in,
    output [31:0] out
);

    assign out = { {26{in[7]}}, in[7:2] }; // Increased replication to 26 and used bits 7:2 of 'in'

endmodule

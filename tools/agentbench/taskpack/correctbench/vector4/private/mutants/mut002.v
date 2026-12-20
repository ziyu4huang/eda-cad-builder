module top_module (
    input [7:0] in,
    output [31:0] out
);

    assign out = { {25{in[7]}}, in[7:1] }; // Increased replication to 25 and used bits 7:1 of 'in'

endmodule

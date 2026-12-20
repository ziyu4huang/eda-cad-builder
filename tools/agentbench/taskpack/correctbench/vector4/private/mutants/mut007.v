module top_module (
    input [7:0] in,
    output [31:0] out
);

    assign out = { {24{in[7]}}, {4{in[7:6]}} }; // Added replication of bits 7:6 of 'in' four times at the end

endmodule

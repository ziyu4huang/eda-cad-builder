module top_module (
    input [7:0] in,
    output [31:0] out
);

    assign out = { {24{in[7]}}, in[7:0] }; // Explicitly specifying the range of 'in', no actual change in behavior

endmodule

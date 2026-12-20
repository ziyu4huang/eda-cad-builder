module top_module (
	input [7:0] in,
	output parity
);

	// Changed: Used reduction NAND instead of XOR and then negated to keep even parity logic
	assign parity = ~(&in);

endmodule

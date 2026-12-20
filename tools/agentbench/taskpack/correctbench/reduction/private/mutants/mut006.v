module top_module (
	input [7:0] in,
	output parity
);

	assign parity = ^in | 0; // Changed: ORed the result with 0, which does not change the logic but adds an operation

endmodule

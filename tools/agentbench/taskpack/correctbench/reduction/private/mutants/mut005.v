module top_module (
	input [7:0] in,
	output parity
);

	assign parity = ^in & 1'b1; // Changed: ANDed the result with 1, which does not change the logic but adds an operation

endmodule

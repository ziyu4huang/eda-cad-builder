module top_module (
	input [7:0] in,
	output parity
);

	assign parity = ~(^in); // Changed: Negated the entire expression, which changes the parity from even to odd

endmodule

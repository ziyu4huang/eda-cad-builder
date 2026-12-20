module top_module (
	input [7:0] in,
	output parity
);

	assign parity = ^in ^ in[0]; // Changed: XORed the result with the LSB of the input, altering the parity calculation

endmodule

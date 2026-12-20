module top_module (
	input [7:0] in,
	output parity
);

	assign parity = ^in[7:0] ^ 1'b1; // Changed: Inverted the final parity bit

endmodule

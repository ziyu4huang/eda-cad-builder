module top_module (
	input [7:0] in,
	output parity
);

	wire intermediate_parity;
	assign intermediate_parity = ^in; // Changed: Introduced an intermediate signal
	assign parity = intermediate_parity;

endmodule

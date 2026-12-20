module top_module (
	input [99:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	// Change: AND operation with constant 1 before AND, no effective change
	assign out_and = &in & 1'b1;
	assign out_or = |in;
	assign out_xor = ^in;
endmodule

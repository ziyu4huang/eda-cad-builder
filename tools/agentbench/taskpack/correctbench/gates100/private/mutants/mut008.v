module top_module (
	input [99:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &in;
	assign out_or = |in;
	// Change: XOR operation with an additional XOR with a constant zero
	assign out_xor = ^in ^ 1'b0;
endmodule

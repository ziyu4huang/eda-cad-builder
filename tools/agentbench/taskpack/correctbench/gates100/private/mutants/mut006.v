module top_module (
	input [99:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &in; // No change
	assign out_or = |in; // No change
	// Change: Reversed XOR operation by inverting inputs then XOR them
	assign out_xor = ^~in;
endmodule

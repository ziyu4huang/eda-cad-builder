module top_module (
	input [99:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &in; // No change
	assign out_or = |in; // No change
	assign out_xor = ~^in; // Change: Negated the XOR output
endmodule

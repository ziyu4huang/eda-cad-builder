module top_module (
	input [99:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &{in[99:50],in[49:0]}; // Change: Explicit concatenation of the same input, no effective change in logic
	assign out_or = |in;
	assign out_xor = ^in;
endmodule

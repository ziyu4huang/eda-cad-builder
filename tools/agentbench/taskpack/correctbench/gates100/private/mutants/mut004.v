module top_module (
	input [99:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &in;
	assign out_or = |in;
	assign out_xor = ^in[99:1]; // Change: XOR operation from bits 99 to 1, excluding bit 0
endmodule

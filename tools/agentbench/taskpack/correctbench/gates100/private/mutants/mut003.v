module top_module (
	input [99:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &in;
	assign out_or = |in[98:0]; // Change: OR operation from bits 98 to 0, excluding bit 99
	assign out_xor = ^in;
endmodule

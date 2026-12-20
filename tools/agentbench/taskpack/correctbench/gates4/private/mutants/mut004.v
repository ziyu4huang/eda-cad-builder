module top_module (
	input [3:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = in[0] & in[1] & in[2]; // Changed: AND operation explicitly defined for bits [2:0], excluding [3]
	assign out_or = |in; // Unchanged
	assign out_xor = ^in; // Unchanged
	
endmodule

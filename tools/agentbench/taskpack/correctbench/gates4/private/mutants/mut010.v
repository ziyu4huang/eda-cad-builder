module top_module (
	input [3:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &in; // Unchanged
	assign out_or = |in; // Unchanged
	assign out_xor = ^in ^ in[0]; // Changed: XOR operation with an additional XOR against in[0]
	
endmodule

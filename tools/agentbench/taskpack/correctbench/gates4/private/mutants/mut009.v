module top_module (
	input [3:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &in; // Unchanged
	assign out_or = |in; // Unchanged
	assign out_xor = ^in ^ 1'b1; // Changed: XOR operation result is inverted
	
endmodule

module top_module (
	input [3:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &(in & 4'b1110); // Changed: AND operation with masked input, forcing bit 0 to 0
	assign out_or = |in; // Unchanged
	assign out_xor = ^in; // Unchanged
	
endmodule

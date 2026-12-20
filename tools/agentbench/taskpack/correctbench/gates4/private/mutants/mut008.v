module top_module (
	input [3:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &in; // Unchanged
	assign out_or = |(in | 4'b0001); // Changed: OR operation with forced bit 0 to 1
	assign out_xor = ^in; // Unchanged
	
endmodule

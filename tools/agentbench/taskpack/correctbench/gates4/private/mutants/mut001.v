module top_module (
	input [3:0] in,
	output out_and,
	output out_or,
	output out_xor
);

	assign out_and = &in; // Unchanged
	assign out_or = |in[3:1]; // Changed: OR operation now uses bits [3:1] instead of [3:0]
	assign out_xor = ^in; // Unchanged
	
endmodule

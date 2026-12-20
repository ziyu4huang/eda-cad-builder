module top_module (
	input a,
	input b,
	input sel,
	output out
);

	// Change: Added redundant bitwise OR with 1'b0 to both a and b.
	assign out = sel ? b | 1'b0 : a | 1'b0;
	
endmodule

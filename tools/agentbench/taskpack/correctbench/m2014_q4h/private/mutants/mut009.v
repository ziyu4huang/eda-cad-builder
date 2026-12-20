module top_module(
	input in,
	output out);
	
	// Changed to add a delay to the assignment, may introduce simulation mismatches
	assign #1 out = in;
endmodule

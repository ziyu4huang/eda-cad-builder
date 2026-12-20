module top_module(
	input x,
	input y,
	output z);

	assign z = (x | ~y) ~^ x; // Changed ^ to ~^ at the end of the expression
	
endmodule

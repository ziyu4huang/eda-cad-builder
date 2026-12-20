module top_module(
	input x,
	input y,
	output z);

	assign z = (x | ~y) | x; // Added | x at the end of the expression
	
endmodule

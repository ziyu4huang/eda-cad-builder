module top_module(
	input x,
	input y,
	output z);

	assign z = (x | ~y) ^ y; // Added ^ y at the end of the expression
	
endmodule

module top_module(
	input x,
	input y,
	output z);

	assign z = (x^~y) & x; // Change: added '~' to 'y' in the expression
endmodule

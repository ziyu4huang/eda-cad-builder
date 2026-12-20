module top_module(
	input x,
	input y,
	output z);

	assign z = (x^y) & ~x; // Change: added '~' to the second 'x' in the expression
endmodule

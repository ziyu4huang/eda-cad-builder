module top_module(
	input x,
	input y,
	output z);

	assign z = (x^y) & y; // Change: replaced 'x' with 'y' in the expression
endmodule

module top_module(
	input x,
	input y,
	output z);

	assign z = (x^y); // Change: removed '& x' from the expression
endmodule

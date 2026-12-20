module top_module(
	input x,
	input y,
	output z);

	assign z = ~(x^y) | y; // Change: Added OR with y, altering functionality.
	
endmodule

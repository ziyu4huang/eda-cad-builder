module top_module(
	input x,
	input y,
	output z);

	assign z = ~(x^y) & x; // Change: Changed OR to AND with x, altering functionality.
	
endmodule

module top_module(
	input x,
	input y,
	output z);

	assign z = (x^y); // Change: Removed the NOT operation, altering functionality.
	
endmodule

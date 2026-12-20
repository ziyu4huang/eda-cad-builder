module top_module(
	input x,
	input y,
	output z);

	assign z = ~(x & y); // Change: Using AND instead of XOR, altering functionality significantly.
	
endmodule

module top_module(
	input x,
	input y,
	output z);

	assign z = ~(x | y); // Change: Using OR instead of XOR, altering functionality.
	
endmodule

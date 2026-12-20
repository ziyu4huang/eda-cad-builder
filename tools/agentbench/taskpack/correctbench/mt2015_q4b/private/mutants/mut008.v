module top_module(
	input x,
	input y,
	output z);

	assign z = ~(x^y) ^ x; // Change: Added XOR with x, altering functionality.
	
endmodule

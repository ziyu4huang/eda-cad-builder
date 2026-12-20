module top_module(
	input x,
	input y,
	output z);

	assign z = (x^y) ^ x; // Change: replaced '&' with '^' for a different operation
endmodule

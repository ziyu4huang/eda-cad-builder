module top_module(
	input x,
	input y,
	output z);

	assign z = ~(x^y); // No change in functionality, just formatting.
	
endmodule

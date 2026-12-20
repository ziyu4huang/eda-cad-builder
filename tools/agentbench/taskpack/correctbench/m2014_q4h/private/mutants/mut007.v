module top_module(
	input in,
	output out);
	
	// Change made to use a ternary operator, logically identical
	assign out = in ? 1'b1 : 1'b0;
endmodule

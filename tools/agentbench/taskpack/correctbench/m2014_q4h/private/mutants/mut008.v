module top_module(
	input in,
	output out);
	
	// Negated the input, then negated it again
	assign out = ~(~in);
endmodule

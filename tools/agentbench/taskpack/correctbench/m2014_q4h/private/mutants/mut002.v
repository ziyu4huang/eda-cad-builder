module top_module(
	input in,
	output out);
	
	assign out = in & in; // AND operation with itself, essentially the same but logically different
endmodule

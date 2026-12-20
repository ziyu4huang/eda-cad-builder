module top_module(
	input in,
	output out);
	
	// Use of buffer operation via ANDing with 1, though logically unnecessary
	assign out = in & 1'b1;
endmodule

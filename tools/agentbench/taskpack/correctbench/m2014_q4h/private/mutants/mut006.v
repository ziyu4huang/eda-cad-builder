module top_module(
	input in,
	output out);
	
	assign out = in; // Original line
	//Added redundant assignment which is functionally the same
	assign out = in;
endmodule

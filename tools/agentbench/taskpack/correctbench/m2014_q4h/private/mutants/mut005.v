module top_module(
	input in,
	output out);
	
	assign out = in ^ in; // XOR operation with itself, should result in 0
endmodule

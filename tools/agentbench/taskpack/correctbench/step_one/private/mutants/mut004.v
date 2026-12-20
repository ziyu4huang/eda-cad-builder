module top_module(
	output one);
	
	assign one = 1'b1 ^ 1'b1; // Changed to XOR operation with itself, resulting in 0

endmodule

module top_module(
	output one);
	
	assign one = 1'b1 ^ 1'b0; // Changed to XOR operation with logic low, effectively the same

endmodule

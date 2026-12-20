module top_module(
	output one);
	
	assign one = ~1'b0; // Used bitwise NOT operator, result is still 1'b1 but expressed differently

endmodule

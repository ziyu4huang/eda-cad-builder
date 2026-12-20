module top_module(
	output one);
	
	assign one = 1'b0; // Changed 1'b1 to 1'b0, so the output always drives 0 (logic low)

endmodule

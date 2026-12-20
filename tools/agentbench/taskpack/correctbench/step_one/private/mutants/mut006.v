module top_module(
	output one);
	
	assign one = 1'b1 & 1'b1; // Changed to AND operation, no change in functionality

endmodule

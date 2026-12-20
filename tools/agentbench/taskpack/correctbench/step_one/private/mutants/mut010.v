module top_module(
	output one);
	
	assign one = 1'b1 ? 1'b1 : 1'b0; // Ternary operation, if 1 then 1 else 0, unchanged functionality but different syntax

endmodule

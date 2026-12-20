module top_module(
	output one);
	
	reg one_reg; // Introduced a reg type
	always @(*) one_reg = 1'b1; // Always block to assign the value
	assign one = one_reg; // Output driven by reg

endmodule

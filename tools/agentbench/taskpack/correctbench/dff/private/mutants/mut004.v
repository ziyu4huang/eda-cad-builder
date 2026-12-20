module top_module(
	input clk,
	input d,
	output reg q);
	
	initial
		q = 1'h1; // Change: Initial value changed from 1'hx to 1'h1.
		
	always @(posedge clk)
		q <= d;
	
endmodule

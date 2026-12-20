module top_module(
	input clk,
	input d,
	output reg q);
	
	initial
		q = 1'hx;
		
	always @(posedge clk)
		q <= d; // Change: No modification, to show the original for comparison.
	
endmodule

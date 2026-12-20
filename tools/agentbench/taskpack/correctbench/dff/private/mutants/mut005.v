module top_module(
	input clk,
	input d,
	output reg q);
	
	initial
		q = 1'hx;
		
	always @(negedge clk) // Change: Triggered on the negative edge of clk instead of positive.
		q <= d;
	
endmodule

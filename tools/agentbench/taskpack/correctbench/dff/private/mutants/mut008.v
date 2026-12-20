module top_module(
	input clk,
	input d,
	output reg q);
	
	initial
		q = 1'hx;
		
	always @(posedge clk)
		q <= d | q; // Change: OR operation between d and q before assignment.
	
endmodule

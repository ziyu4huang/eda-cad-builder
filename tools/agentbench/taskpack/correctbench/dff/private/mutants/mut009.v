module top_module(
	input clk,
	input d,
	output reg q);
	
	initial
		q = 1'hx;
		
	always @(posedge clk)
		q <= d & q; // Change: AND operation between d and q before assignment.
	
endmodule

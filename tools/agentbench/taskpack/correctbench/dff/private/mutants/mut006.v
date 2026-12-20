module top_module(
	input clk,
	input d,
	output reg q);
	
	initial
		q = 1'b0; // Change: Changed width of initial value from 1'hx to 1'b0.
		
	always @(posedge clk)
		q <= d;
	
endmodule

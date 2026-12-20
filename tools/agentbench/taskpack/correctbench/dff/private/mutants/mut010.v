module top_module(
	input clk,
	input d,
	output reg q);
	
	initial
		q = 1'hz; // Change: Initial value changed from 1'hx to high impedance 1'hz.
		
	always @(posedge clk)
		q <= d;
	
endmodule

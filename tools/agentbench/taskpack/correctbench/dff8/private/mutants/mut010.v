module top_module(
	input clk,
	input [7:0] d,
	output reg [7:0] q);
	
	initial
		q = 8'h55; // Change: Initial value set to 0x55.
		
	always @(posedge clk)
		q <= d;
	
endmodule

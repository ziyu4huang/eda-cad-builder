module top_module(
	input clk,
	input [7:0] d,
	output reg [7:0] q);
	
	initial
		q = 8'h0;
		
	always @(negedge clk) // Change: Triggered by the negative edge of clk.
		q <= d;
	
endmodule

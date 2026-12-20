module top_module(
	input clk,
	input [7:0] d,
	output reg [7:0] q);
	
	initial
		q = 8'h0;
		
	always @(posedge clk)
		q <= d & 8'hFF; // Change: AND operation with 0xFF, effectively no change but added operation.
	
endmodule

module top_module(
	input clk,
	input [7:0] d,
	output reg [7:0] q);
	
	initial
		q = 8'h0;
		
	always @(posedge clk)
		q[0] <= d[0]; // Change: Only the LSB is assigned.
		always @(posedge clk)
			q[7:1] <= d[7:1];
	
endmodule

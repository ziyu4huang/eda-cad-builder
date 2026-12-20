module top_module(
	input clk,
	input [7:0] d,
	output reg [7:0] q);
	
	initial
		q = 8'h0;
		
	always @(posedge clk)
		q[7:0] <= {d[0], d[7:1]}; // Change: Rotate left operation.
	
endmodule

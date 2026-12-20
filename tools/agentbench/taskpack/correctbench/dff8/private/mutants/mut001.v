module top_module(
	input clk,
	input [7:0] d,
	output reg [7:0] q);
	
	initial
		q = 8'h0;
		
	always @(posedge clk)
		q <= d ^ 8'hFF; // Change: XOR operation with 0xFF to invert bits.
	
endmodule

module top_module(
	input clk,
	input [7:0] in,
	output reg [7:0] anyedge);
	
	reg [7:0] d_last;
		
	always @(posedge clk) begin
		d_last[7:1] <= in[7:1]; // Change: MSB of d_last never updates
		anyedge <= in ^ d_last;
	end
	
endmodule

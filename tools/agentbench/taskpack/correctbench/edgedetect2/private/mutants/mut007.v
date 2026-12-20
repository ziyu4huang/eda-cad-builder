module top_module(
	input clk,
	input [7:0] in,
	output reg [7:0] anyedge);
	
	reg [7:0] d_last;	
	
	always @(posedge clk) begin
		d_last <= in;
		anyedge[7:0] <= {in[6:0] ^ d_last[6:0], in[7] ^ d_last[7]}; // Change: Swapping MSB processing
	end
	
endmodule

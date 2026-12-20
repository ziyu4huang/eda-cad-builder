module top_module(
	input clk,
	input [7:0] in,
	output reg [7:0] anyedge);
	
	reg [7:0] d_last;	
	
	always @(posedge clk) begin
		d_last <= {d_last[6:0], in[7]}; // Change: shift left and input MSB
		anyedge <= in ^ d_last;
	end
	
endmodule

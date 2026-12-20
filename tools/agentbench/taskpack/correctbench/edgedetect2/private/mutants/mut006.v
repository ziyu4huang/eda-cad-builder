module top_module(
	input clk,
	input [7:0] in,
	output reg [7:0] anyedge);
	
	reg [7:0] d_last;
	
	always @(posedge clk) begin
		d_last <= {in[0], d_last[7:1]}; // Change: Rotate right the d_last on every clock
		anyedge <= in ^ d_last;
	end
	
endmodule

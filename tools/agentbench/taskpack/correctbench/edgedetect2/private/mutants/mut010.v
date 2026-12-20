module top_module(
	input clk,
	input [7:0] in,
	output reg [7:0] anyedge);
	
	reg [7:0] d_last;	
	
	always @(negedge clk) begin // Change: Trigger on negative clock edge
		d_last <= in;
		anyedge <= in ^ d_last;
	end
	
endmodule

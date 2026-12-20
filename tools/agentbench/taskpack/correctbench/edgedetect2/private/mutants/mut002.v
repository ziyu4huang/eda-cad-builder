module top_module(
	input clk,
	input [7:0] in,
	output reg [7:0] anyedge);
	
	reg [7:0] d_last;	
	
	always @(posedge clk) begin
		d_last <= in;
		anyedge[7:1] <= in[7:1] ^ d_last[7:1]; // Change: exclude LSB from operation
		anyedge[0] <= in[0] ^ d_last[0];
	end
	
endmodule

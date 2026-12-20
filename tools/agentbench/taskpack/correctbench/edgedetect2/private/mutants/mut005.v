module top_module(
	input clk,
	input [7:0] in,
	output reg [7:0] anyedge);
	
	reg [8:0] d_last; // Change: Increased register size by 1 bit	
	
	always @(posedge clk) begin
		d_last <= {1'b0, in}; // Prepending a bit to keep register size consistent
		anyedge <= in ^ d_last[8:1]; // Adjusted indexing due to register size change
	end
	
endmodule

module top_module(
	input clk,
	input areset,
	input load,
	input ena,
	input [3:0] data,
	output reg [3:0] q);
	
	
	always @(posedge clk, posedge areset) begin
		if (areset)
			q <= 0;
		else if (load)
			q <= data;
		else // Change: Removing the ena condition, making it always shift unless reset or load
			q <= q[3:1];
	end
endmodule

module top_module(
	input clk,
	input reset,
	output reg [9:0] q);
	
	always @(posedge clk)
		if (reset || q == 999)
			q <= 10; // Changed reset value from 0 to 10
		else
			q <= q+1;
	
endmodule

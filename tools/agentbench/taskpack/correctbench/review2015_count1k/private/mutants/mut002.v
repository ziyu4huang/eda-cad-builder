module top_module(
	input clk,
	input reset,
	output reg [9:0] q);
	
	always @(posedge clk)
		if (reset)
			q <= 1; // Changed reset value from 0 to 1
		else if (q == 999)
			q <= 0;
		else
			q <= q+1;
	
endmodule

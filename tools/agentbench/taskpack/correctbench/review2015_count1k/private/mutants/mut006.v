module top_module(
	input clk,
	input reset,
	output reg [9:0] q);
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else if (q == 999)
			q <= 1; // Changed reset value after reaching 999 from 0 to 1
		else
			q <= q+1;
	
endmodule

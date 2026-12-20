module top_module(
	input clk,
	input reset,
	output reg [9:0] q);
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else if (q == 999)
			q <= q; // Changed reset logic to keep q unchanged when q == 999
		else
			q <= q+1;
	
endmodule

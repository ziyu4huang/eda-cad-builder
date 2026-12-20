module top_module(
	input clk,
	input reset,
	output reg [9:0] q);
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else if (q == 999)
			q <= 0;
		else
			q <= q + 3; // Changed increment from q+1 to q+3
endmodule

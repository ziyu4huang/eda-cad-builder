module top_module(
	input clk,
	input reset,
	output reg [2:0] q); // Changed output register size from 4 bits to 3 bits
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else
			q <= q + 1;
	
endmodule

module top_module(
	input clk,
	input slowena,
	input reset,
	output reg [3:0] q = 1); // Initialized q with 1 instead of default 0
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else if (slowena) begin
			if (q == 9)
				q <= 0;
			else
				q <= q+1;
		end
	
endmodule

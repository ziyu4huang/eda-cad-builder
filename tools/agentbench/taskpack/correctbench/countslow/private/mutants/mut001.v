module top_module(
	input clk,
	input slowena,
	input reset,
	output reg [3:0] q);
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else if (slowena) begin
			if (q == 8) // Changed comparison from 9 to 8
				q <= 0;
			else
				q <= q+1;
		end
	
endmodule

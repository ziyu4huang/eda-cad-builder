module top_module(
	input clk,
	input slowena,
	input reset,
	output reg [3:0] q);
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else if (slowena) begin
			if (q == 9)
				q <= 1; // Changed reset value after reaching 9 from 0 to 1
			else
				q <= q+1;
		end
	
endmodule

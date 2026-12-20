module top_module(
	input clk,
	input slowena,
	input reset,
	output reg [3:0] q);
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else if (slowena) begin
			// Removed the conditional check entirely, always increment
			q <= q+1;
		end
	
endmodule

module top_module(
	input clk,
	input reset,
	output reg [3:0] q);
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else
			q[3:1] <= q[2:0]; // Shift left the bits of q, leaving LSB unchanged
			q[0] <= q[3]; // This was added to rotate the MSB to LSB
	
endmodule

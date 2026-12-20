module top_module(
	input clk,
	input [7:0] d,
	input areset,
	output reg [7:0] q);

	always @(posedge clk, posedge areset)
		if (areset)
			q <= 0;
		else
			q[7:1] <= d[6:0]; // Change: Assigning only lower 7 bits of d to higher 7 bits of q
			q[0] <= d[7]; // Assigning MSB of d to LSB of q
	
endmodule

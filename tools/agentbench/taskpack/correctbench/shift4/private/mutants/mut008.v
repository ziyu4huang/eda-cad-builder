module top_module(
	input clk,
	input areset,
	input load,
	input ena,
	input [3:0] data,
	output reg [3:0] q);
	
	
	always @(posedge clk, posedge areset) begin
		if (areset)
			q <= 0;
		else if (load)
			q <= data;
		else if (ena)
			q[3:0] <= {q[2:0], 1'b0}; // Change: Explicitly defining bit range for q during shift
	end
endmodule

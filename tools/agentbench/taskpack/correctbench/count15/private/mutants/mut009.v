module top_module(
	input clk,
	input reset,
	output reg [3:0] q);
	
	always @(posedge clk) begin
		if (reset)
			q <= 0;
		else
			q <= {q[2:0], q[3]}; // Rotate left the bits of q
	end
	
endmodule

module top_module(
	input clk,
	input reset,
	output reg [4:0] q);
	
	logic [4:0] q_next;
	always @(q) begin
		q_next = {q[3:0], q[4]}; // Mutation: Changed q_next assignment strategy.
		q_next[4] = q[0];
		q_next[2] ^= q[0];
	end
	
	always @(posedge clk) begin
		if (reset)
			q <= 5'h1;
		else
			q <= q_next;
	end
endmodule

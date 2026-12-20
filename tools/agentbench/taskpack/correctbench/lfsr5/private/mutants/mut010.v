module top_module(
	input clk,
	input reset,
	output reg [4:0] q);
	
	logic [4:0] q_next;
	always @(q) begin
		q_next[4:2] = q[3:1]; // Mutation: Changed the shift direction of q_next.
		q_next[1] = q[0];
		q_next[0] = q[4];
		q_next[2] ^= q[0];
	end
	
	always @(posedge clk) begin
		if (reset)
			q <= 5'h1;
		else
			q <= q_next;
	end
endmodule

module top_module(
	input clk,
	input reset,
	output reg [4:0] q);
	
	logic [4:0] q_next;
	always @(q) begin
		q_next = q[4:1];
		q_next[4] = q[0];
		q_next[3] ^= q[0]; // Mutation: Changed bit for XOR from q_next[2] to q_next[3].
	end
	
	always @(posedge clk) begin
		if (reset)
			q <= 5'h1;
		else
			q <= q_next;
	end
endmodule

module top_module(
	input clk,
	input reset,
	output reg [4:0] q);
	
	logic [4:0] q_next;
	always @(q) begin
		q_next = q[4:1];
		q_next[4] = q[0];
		q_next[2] ^= q[0]; // Original: q_next[2] ^= q[0]; Mutation: No change here to highlight this is the original line intended for mutation in the explanation.
	end
	
	always @(posedge clk) begin
		if (reset)
			q <= 5'h1F; // Mutation: Changed reset value from 5'h1 to 5'h1F.
		else
			q <= q_next;
	end
endmodule

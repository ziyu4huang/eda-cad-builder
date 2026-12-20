module top_module(
	input clk,
	input shift_ena,
	input count_ena,
	input data,
	output reg [3:0] q);
	
	always @(posedge clk) begin
		if (shift_ena)
			q <= { q[2:1], data, q[0] }; // Changed bits position in the concatenation
		else if (count_ena)
			q <= q - 1'b1;
	end 
	
endmodule

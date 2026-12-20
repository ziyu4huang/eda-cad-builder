module top_module(
	input clk,
	input shift_ena,
	input count_ena,
	input data,
	output reg [3:0] q);
	
	always @(posedge clk) begin
		if (shift_ena)
			q <= { q[2:0], data }; // Changed from q[2:0] to q[3:1], incorrect shifting
		else if (count_ena)
			q <= q - 1'b1;
	end 
	
endmodule

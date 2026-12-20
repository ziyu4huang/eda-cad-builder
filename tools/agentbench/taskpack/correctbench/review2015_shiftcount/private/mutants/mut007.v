module top_module(
	input clk,
	input shift_ena,
	input count_ena,
	input data,
	output reg [3:0] q);
	
	always @(posedge clk) begin
		if (shift_ena)
			q <= { q[3], q[2:0] }; // Incorrectly shifted q[3] into q[3] again
		else if (count_ena)
			q <= q - 1'b1;
	end 
	
endmodule

module top_module(
	input clk,
	input shift_ena,
	input count_ena,
	input data,
	output reg [3:0] q);
	
	always @(posedge clk) begin
		if (shift_ena)
			q <= { 2'b10, q[1:0] }; // Changed to shift in a constant value at the MSB
		else if (count_ena)
			q <= q - 1'b1;
	end 
	
endmodule

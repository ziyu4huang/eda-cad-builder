module top_module(
	input clk,
	input shift_ena,
	input count_ena,
	input data,
	output reg [3:0] q);
	
	always @(posedge clk) begin
		if (shift_ena)
			q <= { data, q[3:1] }; // Shifted in the data at the MSB, wrong shifting direction
		else if (count_ena)
			q <= q - 1'b1;
	end 
	
endmodule

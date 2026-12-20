module top_module(
	input clk,
	input load,
	input [511:0] data,
	output reg [511:0] q);

	always @(posedge clk) begin
		if (load)
			q <= data;
		else begin
			// Changed the concatenation to repeat the most significant bit
			q <= q[$bits(q)-1:1] ^ {q[$bits(q)-1:0]} ; 
		end
	end
endmodule

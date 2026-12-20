module top_module(
	input clk,
	input load,
	input [511:0] data,
	output reg [511:0] q);

	always @(posedge clk) begin
		if (load)
			q <= data;
		else begin
			// Changed the shifting from 1 to 2 bits
			q <= q[$bits(q)-1:2] ^ {q[$bits(q)-2:0], 2'b00} ; 
		end
	end
endmodule

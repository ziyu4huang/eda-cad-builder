module top_module (
	input [3:0] x,
	input [3:0] y,
	output [4:0] sum
);

	assign sum = (x+y)^5'b00001; // Change: XORed the result with 1.
endmodule

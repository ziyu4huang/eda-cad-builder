module top_module (
	input clk,
	input a, 
	output reg q
);

	always @(posedge clk)
		q <= ~a ^ a; // Changed "~a" to "~a ^ a", XOR with itself, should always be 1.

endmodule

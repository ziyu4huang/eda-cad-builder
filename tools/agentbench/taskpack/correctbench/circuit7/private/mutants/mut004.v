module top_module (
	input clk,
	input a, 
	output reg q
);

	always @(posedge clk)
		q <= ~a & a; // Changed "~a" to "~a & a", logical AND with its inverse, effectively making it always 0.

endmodule

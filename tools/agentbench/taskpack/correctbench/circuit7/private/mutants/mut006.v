module top_module (
	input clk,
	input a, 
	output reg q
);

	always @(posedge clk)
		q <= ~(a & a); // Changed "~a" to "~(a & a)", AND with itself then invert, same as original but more operations.

endmodule

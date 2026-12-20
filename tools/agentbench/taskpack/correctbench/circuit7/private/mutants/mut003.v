module top_module (
	input clk,
	input a, 
	output reg q
);

	always @(posedge clk)
		q <= ~a | a; // Changed "~a" to "~a | a", logical OR with itself, effectively making it always 1.

endmodule

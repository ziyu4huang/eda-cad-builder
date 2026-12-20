module top_module (
	input clk,
	input a, 
	output reg q
);

	always @(posedge clk)
		q <= ~a ^ 1; // Changed "~a" to "~a ^ 1", XOR with 1, effectively inverting the value.

endmodule

module top_module (
	input clk,
	input a, 
	output reg q
);

	always @(posedge clk)
		q <= a; // Changed "~a" to "a".

endmodule

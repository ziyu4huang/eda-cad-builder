module top_module (
	input clk,
	input a, 
	output reg q
);

	always @(negedge clk) // Changed "posedge" to "negedge".
		q <= ~a;

endmodule

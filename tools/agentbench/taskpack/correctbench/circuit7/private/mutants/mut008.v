module top_module (
	input clk,
	input a, 
	output reg q
);

	always @(posedge clk)
		if(a) q <= ~a; else q <= a; // Added an if-else condition, but it effectively does the same as "~a".

endmodule

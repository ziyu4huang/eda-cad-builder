module top_module (
	input clk,
	input w,
	input R,
	input E,
	input L,
	output reg Q
);

	always @(posedge clk)
		if (L)
			Q <= w; // Change: The value of Q is set to w instead of R when L is asserted.
		else if (E)
			Q <= w;
	
endmodule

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
			Q <= R;
		else if (E)
			Q <= 1'b0; // Change: The value of Q is set to a constant 0 when E is asserted.
	
endmodule

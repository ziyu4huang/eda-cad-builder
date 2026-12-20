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
		else if (E) // Original condition
			Q <= w; // Original action
		// Change: Added a redundant else statement that does nothing.
		else
			Q <= Q;
	
endmodule

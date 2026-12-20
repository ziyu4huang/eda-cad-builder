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
			Q <= R; // Original: Q <= R; Mutant: no change, serves as a base for comparison.
		else if (E)
			Q <= !w; // Change: Negated the input w.
	
endmodule

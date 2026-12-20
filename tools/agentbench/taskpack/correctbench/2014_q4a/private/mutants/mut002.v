module top_module (
	input clk,
	input w,
	input R,
	input E,
	input L,
	output reg Q
);

	always @(posedge clk)
		if (!L) // Change: Negated the condition for L.
			Q <= R;
		else if (E)
			Q <= w;
	
endmodule

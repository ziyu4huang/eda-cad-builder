module top_module (
	input clock,
	input a, 
	output reg p,
	output reg q
);

	always @(negedge clock)
		q <= a;
		
	always @(*)
		if (!clock) // Change: Inverted the condition for assigning 'p'
			p = a;
endmodule

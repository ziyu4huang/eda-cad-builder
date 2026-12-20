module top_module (
	input clock,
	input a, 
	output reg p,
	output reg q
);

	always @(negedge clock)
		q <= a;
		
	always @(*)
		if (clock)
			p = !a; // Change: Inverted the assignment to 'p'
endmodule

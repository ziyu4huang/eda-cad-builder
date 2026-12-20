module top_module (
	input clock,
	input a, 
	output reg p,
	output reg q
);

	always @(negedge clock)
		q <= !a; // Change: Inverted the assignment to 'q'
		
	always @(*)
		if (clock)
			p = a;
endmodule

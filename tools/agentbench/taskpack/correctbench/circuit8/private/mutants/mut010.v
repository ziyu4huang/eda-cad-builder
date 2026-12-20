module top_module (
	input clock,
	input a, 
	output reg p,
	output reg q
);

	// Removed the always block for 'q', effectively making 'q' not update based on 'a' and 'clock'
		
	always @(*)
		if (clock)
			p = a;
endmodule

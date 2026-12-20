module top_module (
	input clock,
	input a, 
	output reg p,
	output reg q
);

	always @(posedge clock) // Change: Triggered on positive edge of clock instead of negative
		q <= a;
		
	always @(*)
		if (clock)
			p = a;
endmodule

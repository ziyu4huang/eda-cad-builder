module top_module (
	input clock,
	input a, 
	output reg p,
	output reg q
);

	always @(negedge clock)
		q <= a;
		
	always @(posedge clock) // Change: Triggered on positive edge of clock instead of any change
		p <= a; // Also changed to non-blocking assignment
endmodule

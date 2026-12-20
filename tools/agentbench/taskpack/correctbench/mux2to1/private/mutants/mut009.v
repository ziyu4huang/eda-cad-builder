module top_module (
	input a,
	input b,
	input sel,
	output out
);

	// Change: Directly use !sel for a and sel for b, logically equivalent to original but syntactically different.
	assign out = (!sel & a) | (sel & b);
	
endmodule

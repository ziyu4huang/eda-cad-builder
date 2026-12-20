module top_module (
	input a, 
	input b, 
	input c, 
	input d,
	output q
);

	assign q = c | b; // Minor change: no change (control example, not a valid mutant).

endmodule

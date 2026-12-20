module top_module (
	input a, 
	input b, 
	input c, 
	input d,
	output q
);

	assign q = c | (b & a); // Added a with an AND operation to b

endmodule

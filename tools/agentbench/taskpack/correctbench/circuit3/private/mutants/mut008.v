module top_module (
	input a, 
	input b, 
	input c, 
	input d,
	output q
);

	assign q = (a|!b) & (c|d); // Added ! to b in (a|b)
	
endmodule

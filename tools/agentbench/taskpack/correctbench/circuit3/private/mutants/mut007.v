module top_module (
	input a, 
	input b, 
	input c, 
	input d,
	output q
);

	assign q = (a & b) | (c|d); // Changed | to & for (a|b) and then & to | between (a&b) and (c|d)
	
endmodule

module top_module (
	input a, 
	input b, 
	output q
);

	assign q = (a&b)|a; // Added |a at the end, altering the boolean function
endmodule

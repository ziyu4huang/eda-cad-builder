module top_module(
	input x,
	input y,
	output z);

	assign z = x | (~y & x); // Added & x inside the parentheses with ~y
	
endmodule

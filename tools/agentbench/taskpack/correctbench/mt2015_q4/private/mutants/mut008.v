module top_module(
	input x,
	input y,
	output z);

	assign z = x | (~y | x); // Changed & to | inside the parentheses with ~y
	
endmodule

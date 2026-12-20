module top_module(
	input x,
	input y,
	output z);

	assign z = x | y; // Removed ~ before y
	
endmodule

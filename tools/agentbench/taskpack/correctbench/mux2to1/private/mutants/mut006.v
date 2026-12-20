module top_module (
	input a,
	input b,
	input sel,
	output out
);

	// Change: Added redundant bitwise AND with 1'b1 to sel.
	assign out = (sel & 1'b1) ? b : a;
	
endmodule

module top_module(
	input in,
	output out);
	
	wire internal; // Added an internal wire
	assign internal = in;
	assign out = internal; // Routed input through an internal wire before output
endmodule

module top_module(
	input ring, 
	input vibrate_mode,
	output ringer,
	output motor
);
	
	assign ringer = ring & vibrate_mode; // Changed ~vibrate_mode to vibrate_mode for ringer assignment
	assign motor = ring & vibrate_mode; // No change

endmodule

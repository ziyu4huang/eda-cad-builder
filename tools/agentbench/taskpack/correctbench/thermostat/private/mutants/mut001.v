module top_module(
	input mode,
	input too_cold, 
	input too_hot,
	input fan_on,
	output heater,
	output aircon,
	output fan
);
	
	assign fan = (mode ? too_cold : too_hot) | fan_on; // No change
	assign heater = (mode & too_cold); // No change
	assign aircon = (~mode & too_hot); // No change
	assign heater = (~mode & too_cold); // Change: added incorrect heater control logic for cooling mode
endmodule

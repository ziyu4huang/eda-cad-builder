module top_module(
	input clk, 
	input load, 
	input [9:0] data, 
	output tc
);
	logic [8:0] count_value; // Change: count_value bit width decreased to 9 bits

	always @(posedge clk)
		if(load) count_value <= data[8:0]; // Adjusted for the bit width change
		else if(count_value != 0) count_value <= count_value - 1;

	assign tc = count_value == 0;

endmodule

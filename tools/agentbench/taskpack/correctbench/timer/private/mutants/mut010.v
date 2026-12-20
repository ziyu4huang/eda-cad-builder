module top_module(
	input clk, 
	input load, 
	input [9:0] data, 
	output tc
);
	logic [9:0] count_value;

	always @(posedge clk)
		if(load) count_value <= data;
		else if(count_value != 0) count_value <= count_value - 1;

	assign tc = (count_value == 1); // Change: tc asserts when count_value is 1 instead of 0

endmodule

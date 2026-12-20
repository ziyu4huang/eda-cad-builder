module top_module (
	input [3:0] x,
	input [3:0] y,
	output [4:0] sum
);

	assign sum = {x[3], x} + {y[3], y}; // Change: Extended each operand to 5 bits using MSB before addition.
endmodule

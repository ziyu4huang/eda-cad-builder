module top_module (
	input a,
	input b,
	input cin,
	output cout,
	output sum
);

	assign {sum, cout} = a + b + cin; // Swapped cout and sum in the assignment
endmodule

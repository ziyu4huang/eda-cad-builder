module top_module (
	input a, 
	input b, 
	output q
);

	assign q = a^b; // Changed & to ^, making it an XOR operation
endmodule

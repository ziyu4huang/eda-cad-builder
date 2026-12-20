module top_module (
	input a, 
	input b, 
	input c, 
	input d,
	output q
);

	assign q = c & b & d; // Changed | to & and added d

endmodule

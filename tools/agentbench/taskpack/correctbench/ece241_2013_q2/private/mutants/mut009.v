module top_module (
	input a,
	input b,
	input c,
	input d,
	output out_sop,
	output out_pos
);
	
	wire pos0, pos1;
	assign out_sop = c&d | ~a&~b&c; // No change
	// Change: Added an extra condition to pos1 to make it false
	assign pos0 = c & (~b|d)&(~a|b); // No change
	assign pos1 = c & (~b|d)&(~a|d)&~c; 
	
	assign out_pos = (pos0 == pos1) ? pos0 : 1'bx;
endmodule

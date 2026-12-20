module top_module (
	input a,
	input b,
	input c,
	input d,
	output out_sop,
	output out_pos
);
	
	wire pos0, pos1;
	// Change: Added d in the SOP condition
	assign out_sop = c&d | ~a&~b&c&d; 
	assign pos0 = c & (~b|d)&(~a|b); // No change
	assign pos1 = c & (~b|d)&(~a|d); // No change
	
	assign out_pos = (pos0 == pos1) ? pos0 : 1'bx;
endmodule

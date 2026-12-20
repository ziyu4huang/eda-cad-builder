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
	assign pos0 = c & (~b|d)&(~a|b); // No change
	// Change: Removed the condition involving b in pos1
	assign pos1 = c & (~b|d)&(~a); 
	
	assign out_pos = (pos0 == pos1) ? pos0 : 1'bx;
endmodule

module top_module(
	input clk,
	input d,
	output reg q);
	
	initial
		q = 1'hx;
		
	always @(posedge clk)
		if(d == 1'b1) q <= 1'b1; // Change: Only set q to 1 if d is 1, otherwise no change.
		else q <= q;
	
endmodule

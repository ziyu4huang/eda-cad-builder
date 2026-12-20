module top_module(
	input clk,
	input a, 
	input b,
	output out_assign,
	output reg out_always_comb,
	output reg out_always_ff
);
	
	assign out_assign = a ^ b;
	always @(*) out_always_comb = a ^~ b; // Added inversion to b for out_always_comb
	always @(posedge clk) out_always_ff <= a ^ b;
endmodule

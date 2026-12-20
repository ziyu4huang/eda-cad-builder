module top_module(
	input clk,
	input d,
	output reg q);
	
	reg qp, qn;
    always @(posedge clk)
        qp <= d;
    always @(negedge clk)
        qn <= d;  // No change here
    always @(*)
        q <= qn;  // Changed to always output qn, disregarding clk
endmodule

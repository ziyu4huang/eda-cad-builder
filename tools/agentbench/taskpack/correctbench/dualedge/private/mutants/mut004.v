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
        q <= qp;  // Changed to always output qp, disregarding clk
endmodule

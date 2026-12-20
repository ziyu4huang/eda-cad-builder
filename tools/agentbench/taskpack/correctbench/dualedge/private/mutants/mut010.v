module top_module(
	input clk,
	input d,
	output reg q);
	
	reg qp, qn;
    always @(posedge clk)
        qp <= d;  // No change here
    always @(negedge clk)
        qn <= d;  // No change here
    always @(*)
        q <= qp | qn;  // Logical OR of qp and qn, disregarding clk
endmodule

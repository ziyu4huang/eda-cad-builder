module top_module(
	input clk,
	input d,
	output reg q);
	
	reg qp, qn;
    always @(posedge clk)
        qp <= d;
    always @(negedge clk)
        qn <= d;  
    always @(*)
        q <= qp & qn;  // Logical AND of qp and qn
endmodule

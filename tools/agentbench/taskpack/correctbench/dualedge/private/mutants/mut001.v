module top_module(
	input clk,
	input d,
	output reg q);
	
	reg qp, qn;
    always @(posedge clk)
        qp <= d;  // No change here
    always @(negedge clk)
        qn <= d;  // No change here
    // assign q = clk ? qp : qn; 
    always @(*)
        q <= clk ? qn : qp;  // Swapped qn and qp
endmodule

module top_module(
	input clk,
	input d,
	output reg q);
	
	reg qp, qn;
    always @(posedge clk)
        qp <= d;
    always @(negedge clk)
        qn <= ~d;  // Inverting d on negative edge
    always @(*)
        q <= clk ? qp : qn;
endmodule

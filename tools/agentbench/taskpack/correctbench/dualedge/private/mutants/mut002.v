module top_module(
	input clk,
	input d,
	output reg q);
	
	reg qp, qn;
    always @(posedge clk)
        qp <= ~d;  // Inverting d on positive edge
    always @(negedge clk)
        qn <= d;
    always @(*)
        q <= clk ? qp : qn;
endmodule

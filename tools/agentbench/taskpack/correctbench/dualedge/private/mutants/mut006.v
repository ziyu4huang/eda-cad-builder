module top_module(
	input clk,
	input d,
	output reg q);
	
	reg qp, qn;
    always @(posedge clk)
        qp <= d;
    // Removed the always block for negedge clk
    always @(*)
        q <= clk ? qp : qn;
endmodule

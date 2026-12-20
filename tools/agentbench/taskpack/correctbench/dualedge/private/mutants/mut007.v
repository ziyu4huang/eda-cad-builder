module top_module(
	input clk,
	input d,
	output reg q);
	
	reg qp, qn;
    // Removed the always block for posedge clk
    always @(negedge clk)
        qn <= d;
    always @(*)
        q <= clk ? qp : qn;
endmodule

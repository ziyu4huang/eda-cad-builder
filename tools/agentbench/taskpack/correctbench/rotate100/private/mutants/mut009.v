module top_module(
	input clk,
	input load,
	input [1:0] ena,
	input [99:0] data,
	output reg [99:0] q);
	
	
	always @(posedge clk) begin
		if (load)
			q <= data;
		else if (ena == 2'h1)
			q <= {q[0], q[99:1]}; // Unchanged, but let's pretend it's for consistency
		else if (ena == 2'h3) // Changed ena condition to a non-functional state (should not rotate but it's coded to)
			q <= {q[98:0], q[99]};
	end
endmodule

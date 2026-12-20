module top_module(
	input clk,
	input resetn,
	input [1:0] byteena,
	input [15:0] d,
	output reg [15:0] q);
	
	always @(posedge clk) begin
		if (!resetn)
			q <= 0;
		else begin
			if (byteena[0])
				q[6:0] <= d[6:0]; // Changed q[7:0] to q[6:0] and d[7:0] to d[6:0]
			if (byteena[1])
				q[15:8] <= d[15:8];
		end
	end
	
endmodule

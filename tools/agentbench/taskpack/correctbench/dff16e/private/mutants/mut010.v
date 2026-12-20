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
				q[7:0] <= d[0:7]; // Changed data mapping, inverting the bits order
			if (byteena[1])
				q[15:8] <= d[15:8];
		end
	end
	
endmodule

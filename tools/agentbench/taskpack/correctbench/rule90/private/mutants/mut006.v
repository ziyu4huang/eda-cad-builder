module top_module(
	input clk,
	input load,
	input [511:0] data,
	output reg [511:0] q);

	always @(posedge clk) begin
		if (load)
			q <= data;
		else begin
			// Reduced the output bit width by 1 on the right shift, simulating a boundary error
			q <= q[$bits(q)-1:0] ^ {q[$bits(q)-1:0], 1'b0} ; 
		end
	end
endmodule

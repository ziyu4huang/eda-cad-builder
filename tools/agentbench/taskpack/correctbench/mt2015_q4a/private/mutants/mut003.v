module top_module(
	input x,
	input y,
	output reg z); // Change: 'output' type changed from wire to reg

	always @(x or y) begin
		z = (x^y) & x;
	end
endmodule

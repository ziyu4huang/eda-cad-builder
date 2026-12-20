module top_module (
	input clk,
	input x,
	output z
);
	
	reg [2:0] s = 1; // Changed initial value of s to 1
	
	always @(posedge clk) begin
		s <= { s[2] ^ x, ~s[1] & x, ~s[0] | x };		
	end
	
	assign z = ~|s;
	
endmodule

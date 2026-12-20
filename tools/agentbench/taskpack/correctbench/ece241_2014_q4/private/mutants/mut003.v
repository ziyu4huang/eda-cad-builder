module top_module (
	input clk,
	input x,
	output z
);
	
	reg [2:0] s = 0;
	
	always @(posedge clk) begin
		s <= { s[2] ^ x, s[1] & x, ~s[0] | x }; // Removed complement from the second operation's ~s[1]		
	end
	
	assign z = ~|s;
	
endmodule

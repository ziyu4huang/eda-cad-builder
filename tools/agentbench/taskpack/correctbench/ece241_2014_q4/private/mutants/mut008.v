module top_module (
	input clk,
	input x,
	output z
);
	
	reg [2:0] s = 0;
	
	always @(posedge clk) begin
		s[2] <= s[2] ^ x; // Separated the assignment to individual bits
		s[1] <= ~s[1] & x; // and changed the structure of always block
		s[0] <= ~s[0] | x;		
	end
	
	assign z = ~|s;
	
endmodule

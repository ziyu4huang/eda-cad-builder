module top_module (
	input clk,
	input resetn,
	input in,
	output out
);

	reg [3:0] sr;
	always @(posedge clk) begin
		if (~resetn)
			sr <= '0;
		else 
			sr <= {sr[3:1], in}; // Change: Shift left instead of right, changed sr[2:0] to sr[3:1]
	end
	
	assign out = sr[3];
	

endmodule

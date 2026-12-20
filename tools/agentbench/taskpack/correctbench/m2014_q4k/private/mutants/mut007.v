module top_module (
	input clk,
	input resetn,
	input in,
	output out
);

	reg [3:0] sr;
	always @(posedge clk) begin
		if (~resetn)
			sr[3:1] <= '0; // Change: Only reset upper 3 bits
		else 
			sr <= {sr[2:0], in};
	end
	
	assign out = sr[3];
	

endmodule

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
			sr[3:1] <= {sr[2:0]}; // Change: Only shift the upper 3 bits
	end
	
	assign out = sr[3];
	

endmodule

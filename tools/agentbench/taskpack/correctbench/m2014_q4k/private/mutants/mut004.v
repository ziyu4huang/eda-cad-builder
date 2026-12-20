module top_module (
	input clk,
	input resetn,
	input in,
	output out
);

	reg [3:0] sr = '0; // Change: Initialized sr with '0 at declaration
	always @(posedge clk) begin
		if (~resetn)
			sr <= '0;
		else 
			sr <= {sr[2:0], in};
	end
	
	assign out = sr[3];
	

endmodule

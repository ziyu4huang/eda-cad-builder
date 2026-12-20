module top_module (
	input clk,
	input resetn,
	input in,
	output out
);

	reg [4:0] sr; // Change: Increased size of shift register to 5 bits
	always @(posedge clk) begin
		if (~resetn)
			sr <= '0;
		else 
			sr <= {sr[3:0], in}; // Adjusted to shift with new size
	end
	
	assign out = sr[4]; // Adjusted output bit selection
	

endmodule

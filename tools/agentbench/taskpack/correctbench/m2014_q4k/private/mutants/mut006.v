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
			sr <= {in, sr[3:1]}; // Change: Changed shift direction, inserting 'in' at MSB
	end
	
	assign out = sr[0]; // Change: Output taken from LSB
	

endmodule

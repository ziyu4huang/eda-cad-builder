module top_module (
	input x3,
	input x2,
	input x1,
	output f
);
	
	assign f = ( ~x3 & x2 & ~x1 ) | 
				( x3 & x2 & x1 ) | // Change: Removed one of the middle conditions, altering the logic.
				( x3 & x2 & x1 ) ; // Repeated the last condition for effect.
	
endmodule

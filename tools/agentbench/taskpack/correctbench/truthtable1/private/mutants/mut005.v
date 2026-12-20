module top_module (
	input x3,
	input x2,
	input x1,
	output f
);
	
	assign f = ( ~x3 & x2 & ~x1 ) | 
				( ~x3 & x2 & x1 ) |
				( ~x3 & ~x2 & x1 ) | // Change: Changed x3 to ~x3 and x2 to ~x2.
				( x3 & x2 & x1 ) ;
	
endmodule

module top_module (
	input x3,
	input x2,
	input x1,
	output f
);
	assign f = ( ~x3 & x2 & ~x1 ) | 
				( ~x3 & x2 ) | // Change: Removed & x1 similar to mutant 2 but documenting as a separate change.
				( x3 & x2 & x1 ) | // Removed one condition, making it a different logical operation.
				( x3 & x2 & x1 ) ;
	
endmodule

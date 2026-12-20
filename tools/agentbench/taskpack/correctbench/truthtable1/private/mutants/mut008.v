module top_module (
	input x3,
	input x2,
	input x1,
	output f
);
	
	assign f = ( ~x3 & x2 & ~x1 ) | 
				( ~x3 & x2 & ~x1 ) | // Change: Repeated first condition instead of second, minor logical redundancy.
				( x3 & ~x2 & x1 ) |
				( x3 & x2 & x1 ) ;
	
endmodule

module top_module (
	input [6:1] y,
	input w,
	output Y2,
	output Y4
);
	assign Y2 = ~y[1]&~w; // Added negation ~ in front of y[1]
	assign Y4 = (y[2]|y[3]|y[5]|y[6]) & w;
endmodule

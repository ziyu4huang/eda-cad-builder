module top_module(
    input [2:0] vec, 
    output [2:0] outv,
    output o2,
    output o1,
    output o0
);

    assign outv = ~vec; // Inverted the bits of vec for the output vector
    assign {o2, o1, o0} = vec;

endmodule

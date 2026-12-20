module top_module(
    input [2:0] vec, 
    output [2:0] outv,
    output o2,
    output o1,
    output o0
);

    assign outv = {3{vec[0]}}; // Replicated the first bit of vec across the outv
    assign {o2, o1, o0} = vec;

endmodule

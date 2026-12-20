module top_module(
    input [2:0] vec, 
    output [2:0] outv,
    output o2,
    output o1,
    output o0
);

    assign outv = vec;
    assign {o2, o1} = vec[2:1]; // Only assigned the first two bits, leaving o0 disconnected
    // o0 is not assigned

endmodule

module top_module(
    input [2:0] vec, 
    output [2:0] outv,
    output o2,
    output o1,
    output o0
);

    assign outv = vec;
    assign {o2, o0, o1} = vec; // Swapped o1 and o0 in the bit assignment

endmodule

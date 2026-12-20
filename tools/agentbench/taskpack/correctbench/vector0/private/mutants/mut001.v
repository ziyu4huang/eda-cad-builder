module top_module(
    input [2:0] vec, 
    output [2:0] outv,
    output o2,
    output o1,
    output o0
);

    assign outv = vec;
    assign {o2, o1, o0} = {vec[1], vec[0], vec[2]}; // Changed the ordering in the bit assignment

endmodule

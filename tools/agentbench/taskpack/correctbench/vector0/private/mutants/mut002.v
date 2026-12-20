module top_module(
    input [2:0] vec, 
    output [2:0] outv,
    output o2,
    output o1,
    output o0
);

    assign outv = {vec[0], vec[2], vec[1]}; // Changed the order of bits in the output vector
    assign {o2, o1, o0} = vec;

endmodule

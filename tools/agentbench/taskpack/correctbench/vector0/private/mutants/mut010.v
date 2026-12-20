module top_module(
    input [2:0] vec, 
    output [2:0] outv,
    output o2,
    output o1,
    output o0
);

    assign outv = {vec[2], vec[2:1]}; // Incorrect bit-width for assignment, potentially causing a warning
    assign {o2, o1, o0} = vec;

endmodule

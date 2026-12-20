module top_module(
    input [2:0] vec, 
    output [2:0] outv,
    output o2,
    output o1,
    output o0
);

    assign outv = vec;
    assign {o2, o1, o0} = {2'b00, vec[0]}; // Only the least significant bit of vec is used, zeros for others

endmodule

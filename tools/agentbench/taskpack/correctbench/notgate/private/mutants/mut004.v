module top_module(
    input in,
    output out
);
    
    assign out = ~in & in; // Mutation: Added AND operation with its inverse, making the output always 0.

endmodule

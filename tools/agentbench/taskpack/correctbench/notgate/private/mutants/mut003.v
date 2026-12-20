module top_module(
    input in,
    output out
);
    
    assign out = ~in | in; // Mutation: Added OR operation with the same input, making the output always 1.

endmodule

module top_module(
    input in,
    output out
);
    
    assign out = ~in; // Mutation: No change, control mutation to establish a baseline difference.

endmodule

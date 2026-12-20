module top_module(
    input in,
    output out
);
    
    wire temp; // Mutation: Introduced an intermediary wire but not used.
    assign out = ~in;
    
endmodule

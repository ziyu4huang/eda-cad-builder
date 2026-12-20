module top_module(
    input a, 
    input b,
    output out
);

    assign out = ~((a | b) | a); // Changed the NOR operation to include an OR with 'a'
    
endmodule

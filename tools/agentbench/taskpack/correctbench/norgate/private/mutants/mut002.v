module top_module(
    input a, 
    input b,
    output out
);

    assign out = ~(a | b | a); // Added an extra 'a' in the NOR operation
    
endmodule

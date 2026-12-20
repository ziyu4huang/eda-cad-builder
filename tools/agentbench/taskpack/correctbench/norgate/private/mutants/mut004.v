module top_module(
    input a, 
    input b,
    output out
);

    assign out = ~(a | b) | a; // Added an OR operation with 'a'
    
endmodule

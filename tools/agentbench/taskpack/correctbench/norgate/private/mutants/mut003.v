module top_module(
    input a, 
    input b,
    output out
);

    assign out = ~(a | b) & a; // Added an AND operation with 'a'
    
endmodule

module top_module(
    input a, 
    input b,
    output out
);
    
    assign out = a | b; // Changed & to | to create an OR gate instead of an AND gate
    
endmodule

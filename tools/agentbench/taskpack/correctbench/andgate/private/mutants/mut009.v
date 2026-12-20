module top_module(
    input a, 
    input b,
    output out
);
    
    assign out = !a & b; // Used logical NOT on a instead of bitwise NOT
    
endmodule

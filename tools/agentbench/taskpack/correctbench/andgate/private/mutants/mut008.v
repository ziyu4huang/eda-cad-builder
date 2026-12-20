module top_module(
    input a, 
    input b,
    output out
);
    
    assign out = (a & a) & (b & b); // Used each input twice redundantly
    
endmodule

module top_module(
    input a, 
    input b,
    output out
);
    
    assign out = a && b; // Changed bitwise AND to logical AND (though in Verilog, this is typically the same for single-bit inputs)
    
endmodule

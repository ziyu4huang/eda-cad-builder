module top_module(
    output out);
    
    assign out = 1'bz; // Changed output to high impedance state 'z', differing in behavior

endmodule

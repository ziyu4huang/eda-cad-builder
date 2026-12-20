module top_module (
    input a,
    input b,
    input c,
    output w,
    output x,
    output y,
    output z  );
    
    assign {w,x,y,z} = {b,a,b,c}; // Changed the mapping from {a,b,b,c} to {b,a,b,c}
    
endmodule

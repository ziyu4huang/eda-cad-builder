module top_module (
    input a,
    input b,
    input c,
    output w,
    output x,
    output y,
    output z  );
    
    assign {w,x,y,z} = {a,b,c,b}; // Changed the order in the assignment to {a,b,c,b}
    
endmodule

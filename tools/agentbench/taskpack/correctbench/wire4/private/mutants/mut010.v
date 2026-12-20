module top_module (
    input a,
    input b,
    input c,
    output w,
    output x,
    output y,
    output z  );
    
    assign {w,x,y,z} = {a,b,b,c,1'b1}; // Added an extra 1'b1 at the end, which will cause mismatch in assignment
    
endmodule

module top_module (
    input a,
    input b,
    input c,
    output w,
    output x,
    output y,
    output z  );
    
    assign {w,x,z,y} = {a,b,b,c}; // Changed the output order to {w,x,z,y}
    
endmodule

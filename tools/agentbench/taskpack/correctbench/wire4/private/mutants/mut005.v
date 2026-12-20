module top_module (
    input a,
    input b,
    input c,
    output w,
    output x,
    output y,
    output z  );
    
    assign {w,x,y,z} = {a,a,b,c}; // Changed second input from 'b' to 'a' in assignment
    
endmodule

module top_module (
    input d,
    input ena,
    output logic q
);

    always@(*) begin
        if (ena)
            q = d;
        else
            q = d; // Added redundant else that does the same as the if condition
    end

endmodule

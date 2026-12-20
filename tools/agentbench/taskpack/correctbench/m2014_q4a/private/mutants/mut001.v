module top_module (
    input d,
    input ena,
    output logic q
);

    always@(*) begin
        if (ena)
            q = !d; // Changed q = d to q = !d (complement of d)
    end

endmodule

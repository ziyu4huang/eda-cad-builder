module top_module (
    input d,
    input ena,
    output logic q
);

    always@(d) begin // Changed sensitivity list from * to d
        if (ena)
            q = d;
    end

endmodule

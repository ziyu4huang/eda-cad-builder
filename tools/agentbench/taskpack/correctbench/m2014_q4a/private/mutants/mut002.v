module top_module (
    input d,
    input ena,
    output logic q
);

    always@(ena) begin // Changed sensitivity list from * to ena
        if (ena)
            q = d;
    end

endmodule

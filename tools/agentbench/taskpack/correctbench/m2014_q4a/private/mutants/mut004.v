module top_module (
    input d,
    input ena,
    output logic q
);

    always@(*) begin
        if (ena)
            q <= d; // Changed blocking assignment (=) to non-blocking (<=)
    end

endmodule

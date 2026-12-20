`timescale 1ns/1ps

module tb_mux2to1;
    reg [7:0] a, b;
    reg sel;
    wire [7:0] y;

    mux2to1 uut (
        .a(a),
        .b(b),
        .sel(sel),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    initial begin
        $display("Testing 2-to-1 Multiplexer...");

        // Test with various values
        for (i = 0; i < 10; i = i + 1) begin
            a = $random;
            b = $random;

            // Test sel = 0 (should select a)
            sel = 0; #10;
            if (y === a) begin
                pass_count = pass_count + 1;
                $display("[PASS] sel=0: y=%h (a=%h, b=%h)", y, a, b);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] sel=0: y=%h, expected a=%h", y, a);
            end

            // Test sel = 1 (should select b)
            sel = 1; #10;
            if (y === b) begin
                pass_count = pass_count + 1;
                $display("[PASS] sel=1: y=%h (a=%h, b=%h)", y, a, b);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] sel=1: y=%h, expected b=%h", y, b);
            end
        end

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);

        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=================================");

        $finish;
    end
endmodule

`timescale 1ns/1ps

module tb_ripple_carry_4bit;
    reg [3:0] a, b;
    reg cin;
    wire [3:0] sum;
    wire cout;

    ripple_carry_4bit uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer i, j, k;
    reg [4:0] expected;

    initial begin
        $display("Testing 4-bit Ripple Carry Adder...");

        // Exhaustive test: all 512 combinations (16 x 16 x 2)
        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                for (k = 0; k < 2; k = k + 1) begin
                    a = i[3:0];
                    b = j[3:0];
                    cin = k[0];
                    #10;

                    expected = a + b + cin;

                    if ({cout, sum} === expected) begin
                        pass_count = pass_count + 1;
                    end else begin
                        fail_count = fail_count + 1;
                        $display("[FAIL] a=%d b=%d cin=%d -> {cout,sum}={%b,%b} (expected %b)",
                                 a, b, cin, cout, sum, expected);
                    end
                end
            end
        end

        // Print pass count for representative cases
        $display("[INFO] Exhaustive test complete: tested all 512 input combinations");

        if (fail_count == 0)
            $display("[PASS] All 512 test cases passed");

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

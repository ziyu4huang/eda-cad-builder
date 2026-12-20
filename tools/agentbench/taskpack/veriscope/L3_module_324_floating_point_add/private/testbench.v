`timescale 1ns/1ps

module tb_fp16_adder;

    reg [15:0] a;
    reg [15:0] b;
    wire [15:0] sum;

    fp16_adder uut (
        .a(a),
        .b(b),
        .sum(sum)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_fp16;
        input [15:0] in_a;
        input [15:0] in_b;
        input [15:0] expected;
        input [255:0] test_desc;
        begin
            a = in_a;
            b = in_b;
            #10;
            test_num = test_num + 1;
            if (sum === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - a=0x%04h b=0x%04h sum=0x%04h (exp 0x%04h)",
                         test_num, test_desc, in_a, in_b, sum, expected);
            end
        end
    endtask

    initial begin
        $display("Testing FP16 Adder...");

        // Zero tests
        check_fp16(16'h0000, 16'h0000, 16'h0000, "+0 + +0");
        check_fp16(16'h0000, 16'h8000, 16'h0000, "+0 + -0");
        check_fp16(16'h8000, 16'h8000, 16'h0000, "-0 + -0");

        // Zero + normal
        check_fp16(16'h3C00, 16'h0000, 16'h3C00, "1.0 + 0");
        check_fp16(16'h0000, 16'h4000, 16'h4000, "0 + 2.0");

        // Normal + normal (same sign)
        check_fp16(16'h3C00, 16'h3C00, 16'h4000, "1.0 + 1.0");
        check_fp16(16'h4000, 16'h4000, 16'h4400, "2.0 + 2.0");
        check_fp16(16'h3C00, 16'h4000, 16'h4200, "1.0 + 2.0");
        check_fp16(16'h4200, 16'h3C00, 16'h4400, "3.0 + 1.0");

        // Normal + normal (different sign, cancel)
        check_fp16(16'hBC00, 16'h3C00, 16'h0000, "-1.0 + 1.0");
        check_fp16(16'h3C00, 16'hBC00, 16'h0000, "1.0 + -1.0");

        // Normal + normal (same negative sign)
        check_fp16(16'hBC00, 16'hBC00, 16'hC000, "-1.0 + -1.0");

        // Normal + normal (different sign, positive result)
        check_fp16(16'h4400, 16'hC000, 16'h4000, "4.0 + -2.0");
        check_fp16(16'hC000, 16'h4400, 16'h4000, "-2.0 + 4.0");

        // Infinity tests
        check_fp16(16'h7C00, 16'h3C00, 16'h7C00, "+inf + 1.0");
        check_fp16(16'h3C00, 16'h7C00, 16'h7C00, "1.0 + +inf");
        check_fp16(16'hFC00, 16'h3C00, 16'hFC00, "-inf + 1.0");
        check_fp16(16'h7C00, 16'h7C00, 16'h7C00, "+inf + +inf");
        check_fp16(16'hFC00, 16'hFC00, 16'hFC00, "-inf + -inf");
        check_fp16(16'h7C00, 16'hFC00, 16'h7E00, "+inf + -inf");

        // NaN tests
        check_fp16(16'h7E00, 16'h3C00, 16'h7E00, "NaN + 1.0");
        check_fp16(16'h3C00, 16'h7E00, 16'h7E00, "1.0 + NaN");

        // More normal additions
        check_fp16(16'h4500, 16'h4500, 16'h4900, "5.0 + 5.0");
        check_fp16(16'h4900, 16'hC500, 16'h4500, "10.0 + -5.0");
        check_fp16(16'h3800, 16'h3800, 16'h3C00, "0.5 + 0.5");
        check_fp16(16'h3C00, 16'hB800, 16'h3800, "1.0 + -0.5");
        check_fp16(16'h5000, 16'h5000, 16'h5400, "32.0 + 32.0");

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

    // Timeout
    initial begin
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

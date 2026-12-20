`timescale 1ns/1ps

module tb_accumulator_8bit;

    reg clk, rst, enable;
    reg [7:0] data_in;
    wire [15:0] accum;

    accumulator_8bit uut(.clk(clk), .rst(rst), .enable(enable), .data_in(data_in), .accum(accum));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; enable = 0; data_in = 8'd0;
        #20;
        rst = 0;

        // After reset, accum should be 0
        #10;
        if (accum === 16'd0) begin
            $display("[PASS] accum=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: accum=%0d, expected 0", accum);
            fail_count = fail_count + 1;
        end

        // Add 10 (accum should become 10)
        enable = 1; data_in = 8'd10;
        #10;
        if (accum === 16'd10) begin
            $display("[PASS] accum=10 after adding 10");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 10", accum);
            fail_count = fail_count + 1;
        end

        // Add 20 (accum should become 30)
        data_in = 8'd20;
        #10;
        if (accum === 16'd30) begin
            $display("[PASS] accum=30 after adding 20");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 30", accum);
            fail_count = fail_count + 1;
        end

        // Add 30 (accum should become 60)
        data_in = 8'd30;
        #10;
        if (accum === 16'd60) begin
            $display("[PASS] accum=60 after adding 30");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 60", accum);
            fail_count = fail_count + 1;
        end

        // Disable enable, data_in changes but accum should hold
        enable = 0; data_in = 8'd100;
        #10;
        if (accum === 16'd60) begin
            $display("[PASS] accum=60 holds when enable=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 60 (enable=0)", accum);
            fail_count = fail_count + 1;
        end

        // Another cycle with enable=0
        #10;
        if (accum === 16'd60) begin
            $display("[PASS] accum=60 still holds when enable=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 60", accum);
            fail_count = fail_count + 1;
        end

        // Re-enable and add 40 (accum should become 100)
        enable = 1; data_in = 8'd40;
        #10;
        if (accum === 16'd100) begin
            $display("[PASS] accum=100 after re-enabling and adding 40");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 100", accum);
            fail_count = fail_count + 1;
        end

        // Add 155 (accum should become 255)
        data_in = 8'd155;
        #10;
        if (accum === 16'd255) begin
            $display("[PASS] accum=255 after adding 155");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 255", accum);
            fail_count = fail_count + 1;
        end

        // Add 1 (accum should become 256, testing beyond 8-bit range)
        data_in = 8'd1;
        #10;
        if (accum === 16'd256) begin
            $display("[PASS] accum=256 (exceeds 8-bit, uses 16-bit width)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 256", accum);
            fail_count = fail_count + 1;
        end

        // Add 255 (max 8-bit value), accum should become 511
        data_in = 8'd255;
        #10;
        if (accum === 16'd511) begin
            $display("[PASS] accum=511 after adding 255");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 511", accum);
            fail_count = fail_count + 1;
        end

        // Add 0, accum should stay 511
        data_in = 8'd0;
        #10;
        if (accum === 16'd511) begin
            $display("[PASS] accum=511 after adding 0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 511", accum);
            fail_count = fail_count + 1;
        end

        // Test reset while accumulating
        data_in = 8'd50;
        #10;  // accum = 561
        rst = 1;
        #10;
        rst = 0;
        if (accum === 16'd0) begin
            $display("[PASS] accum=0 after mid-operation reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d after reset, expected 0", accum);
            fail_count = fail_count + 1;
        end

        // Add after reset (accum should become 50)
        data_in = 8'd50;
        #10;
        if (accum === 16'd50) begin
            $display("[PASS] accum=50 after adding 50 post-reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 50", accum);
            fail_count = fail_count + 1;
        end

        // Add 200 (accum should become 250)
        data_in = 8'd200;
        #10;
        if (accum === 16'd250) begin
            $display("[PASS] accum=250 after adding 200");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 250", accum);
            fail_count = fail_count + 1;
        end

        // Add 250 (accum should become 500)
        data_in = 8'd250;
        #10;
        if (accum === 16'd500) begin
            $display("[PASS] accum=500 after adding 250");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 500", accum);
            fail_count = fail_count + 1;
        end

        // Disable and hold
        enable = 0;
        #10;
        if (accum === 16'd500) begin
            $display("[PASS] accum=500 holds after disable");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] accum=%0d, expected 500", accum);
            fail_count = fail_count + 1;
        end

        #10;

        // Summary
        $display("-----------------------------");
        $display("Pass: %0d, Fail: %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule

`timescale 1ns/1ps

module tb_running_max_8;

    reg clk, rst, valid;
    reg [7:0] data_in;
    wire [7:0] max_val;

    running_max_8 uut(.clk(clk), .rst(rst), .data_in(data_in), .valid(valid), .max_val(max_val));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; valid = 0; data_in = 8'd0;
        #20;
        rst = 0;

        // After reset, max_val should be 0
        #10;
        if (max_val === 8'd0) begin
            $display("[PASS] max_val=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: max_val=%0d, expected 0", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 50 with valid=1, max should become 50
        valid = 1; data_in = 8'd50;
        #10;
        if (max_val === 8'd50) begin
            $display("[PASS] max_val=50 after input 50");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 50", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 30 with valid=1, max should stay 50
        data_in = 8'd30;
        #10;
        if (max_val === 8'd50) begin
            $display("[PASS] max_val=50 after input 30 (no update)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 50", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 80 with valid=1, max should become 80
        data_in = 8'd80;
        #10;
        if (max_val === 8'd80) begin
            $display("[PASS] max_val=80 after input 80");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 80", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 10 with valid=1, max should stay 80
        data_in = 8'd10;
        #10;
        if (max_val === 8'd80) begin
            $display("[PASS] max_val=80 after input 10 (no update)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 80", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 90 with valid=1, max should become 90
        data_in = 8'd90;
        #10;
        if (max_val === 8'd90) begin
            $display("[PASS] max_val=90 after input 90");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 90", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 5 with valid=1, max should stay 90
        data_in = 8'd5;
        #10;
        if (max_val === 8'd90) begin
            $display("[PASS] max_val=90 after input 5 (no update)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 90", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 85 with valid=1, max should stay 90
        data_in = 8'd85;
        #10;
        if (max_val === 8'd90) begin
            $display("[PASS] max_val=90 after input 85 (no update)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 90", max_val);
            fail_count = fail_count + 1;
        end

        // Test valid=0: feed 255 but valid=0, max should stay 90
        valid = 0; data_in = 8'd255;
        #10;
        if (max_val === 8'd90) begin
            $display("[PASS] max_val=90 with valid=0 and data_in=255");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 90 (valid=0)", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 200 with valid=1, max should become 200
        valid = 1; data_in = 8'd200;
        #10;
        if (max_val === 8'd200) begin
            $display("[PASS] max_val=200 after input 200");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 200", max_val);
            fail_count = fail_count + 1;
        end

        // Test reset mid-operation
        rst = 1;
        #10;
        rst = 0;
        if (max_val === 8'd0) begin
            $display("[PASS] max_val=0 after mid-operation reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d after reset, expected 0", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 42 after reset, max should become 42
        data_in = 8'd42;
        #10;
        if (max_val === 8'd42) begin
            $display("[PASS] max_val=42 after post-reset input 42");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 42", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 255 (max possible), max should become 255
        data_in = 8'd255;
        #10;
        if (max_val === 8'd255) begin
            $display("[PASS] max_val=255 after input 255");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 255", max_val);
            fail_count = fail_count + 1;
        end

        // Feed 0, max should stay 255
        data_in = 8'd0;
        #10;
        if (max_val === 8'd255) begin
            $display("[PASS] max_val=255 after input 0 (no update)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] max_val=%0d, expected 255", max_val);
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

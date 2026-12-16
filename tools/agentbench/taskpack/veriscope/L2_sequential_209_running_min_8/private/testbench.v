`timescale 1ns/1ps

module tb_running_min_8;

    reg clk, rst, valid;
    reg [7:0] data_in;
    wire [7:0] min_val;

    running_min_8 uut(.clk(clk), .rst(rst), .data_in(data_in), .valid(valid), .min_val(min_val));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; valid = 0; data_in = 8'd0;
        #20;
        rst = 0;

        // After reset, min_val should be 255
        #10;
        if (min_val === 8'd255) begin
            $display("[PASS] min_val=255 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: min_val=%0d, expected 255", min_val);
            fail_count = fail_count + 1;
        end

        // Feed 200 with valid=1, min should become 200
        valid = 1; data_in = 8'd200;
        #10;
        if (min_val === 8'd200) begin
            $display("[PASS] min_val=200 after input 200");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 200", min_val);
            fail_count = fail_count + 1;
        end

        // Feed 150 with valid=1, min should become 150
        data_in = 8'd150;
        #10;
        if (min_val === 8'd150) begin
            $display("[PASS] min_val=150 after input 150");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 150", min_val);
            fail_count = fail_count + 1;
        end

        // Feed 180 with valid=1, min should stay 150
        data_in = 8'd180;
        #10;
        if (min_val === 8'd150) begin
            $display("[PASS] min_val=150 after input 180 (no update)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 150", min_val);
            fail_count = fail_count + 1;
        end

        // Feed 100 with valid=1, min should become 100
        data_in = 8'd100;
        #10;
        if (min_val === 8'd100) begin
            $display("[PASS] min_val=100 after input 100");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 100", min_val);
            fail_count = fail_count + 1;
        end

        // Feed 120 with valid=1, min should stay 100
        data_in = 8'd120;
        #10;
        if (min_val === 8'd100) begin
            $display("[PASS] min_val=100 after input 120 (no update)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 100", min_val);
            fail_count = fail_count + 1;
        end

        // Feed 50 with valid=1, min should become 50
        data_in = 8'd50;
        #10;
        if (min_val === 8'd50) begin
            $display("[PASS] min_val=50 after input 50");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 50", min_val);
            fail_count = fail_count + 1;
        end

        // Feed 250 with valid=1, min should stay 50
        data_in = 8'd250;
        #10;
        if (min_val === 8'd50) begin
            $display("[PASS] min_val=50 after input 250 (no update)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 50", min_val);
            fail_count = fail_count + 1;
        end

        // Test valid=0: feed 0 but valid=0, min should stay 50
        valid = 0; data_in = 8'd0;
        #10;
        if (min_val === 8'd50) begin
            $display("[PASS] min_val=50 with valid=0 and data_in=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 50 (valid=0)", min_val);
            fail_count = fail_count + 1;
        end

        // Feed 10 with valid=1, min should become 10
        valid = 1; data_in = 8'd10;
        #10;
        if (min_val === 8'd10) begin
            $display("[PASS] min_val=10 after input 10");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 10", min_val);
            fail_count = fail_count + 1;
        end

        // Test reset mid-operation
        rst = 1;
        #10;
        rst = 0;
        if (min_val === 8'd255) begin
            $display("[PASS] min_val=255 after mid-operation reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d after reset, expected 255", min_val);
            fail_count = fail_count + 1;
        end

        // Feed 0 after reset, min should become 0
        data_in = 8'd0;
        #10;
        if (min_val === 8'd0) begin
            $display("[PASS] min_val=0 after post-reset input 0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 0", min_val);
            fail_count = fail_count + 1;
        end

        // Feed 5, min should stay 0
        data_in = 8'd5;
        #10;
        if (min_val === 8'd0) begin
            $display("[PASS] min_val=0 after input 5 (no update)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] min_val=%0d, expected 0", min_val);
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

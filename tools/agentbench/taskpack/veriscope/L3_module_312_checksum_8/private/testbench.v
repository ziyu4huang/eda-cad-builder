`timescale 1ns/1ps

module tb_checksum_8;

    reg clk;
    reg rst;
    reg [7:0] data_in;
    reg valid;
    wire [7:0] checksum;

    checksum_8 uut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .valid(valid),
        .checksum(checksum)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    always #5 clk = ~clk;

    // Reference model for ones-complement accumulator
    reg [7:0] ref_accum;
    reg [8:0] ref_sum;
    reg [7:0] ref_folded;

    task feed_and_check;
        input [7:0] din;
        input [7:0] exp_checksum;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            data_in = din;
            valid = 1;
            @(posedge clk); #1;
            valid = 0;
            if (checksum === exp_checksum) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - checksum=%h(exp %h)",
                         test_num, test_desc, checksum, exp_checksum);
            end
        end
    endtask

    task check_hold;
        input [7:0] exp_checksum;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            valid = 0;
            @(posedge clk); #1;
            if (checksum === exp_checksum) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - checksum=%h(exp %h)",
                         test_num, test_desc, checksum, exp_checksum);
            end
        end
    endtask

    // Ones-complement add helper
    function [7:0] oc_add;
        input [7:0] a;
        input [7:0] b;
        reg [8:0] s;
        begin
            s = {1'b0, a} + {1'b0, b};
            oc_add = s[7:0] + {7'd0, s[8]};
        end
    endfunction

    integer i;
    reg [7:0] running_accum;

    initial begin
        $display("Testing 8-bit Ones-Complement Checksum...");
        clk = 0;
        rst = 0;
        data_in = 8'd0;
        valid = 0;

        // Test 1: Reset
        rst = 1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (checksum === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: reset checksum=%h(exp FF)", test_num, checksum);
        end
        rst = 0;

        // Test 2: Single byte 0x45
        // accum = 0 + 0x45 = 0x45, checksum = ~0x45 = 0xBA
        feed_and_check(8'h45, 8'hBA, "single byte 45");

        // Test 3: Add 0x23 -> accum = 0x45+0x23 = 0x68, checksum = ~0x68 = 0x97
        feed_and_check(8'h23, 8'h97, "add 23");

        // Test 4: Hold test
        check_hold(8'h97, "hold after 23");

        // Test 5: Reset and add 0xFF
        rst = 1; @(posedge clk); #1; rst = 0;
        // accum=0, add FF -> accum=0xFF, checksum=~0xFF=0x00
        feed_and_check(8'hFF, 8'h00, "add FF from zero");

        // Test 6: Add 0x01 -> accum=0xFF+0x01=0x100, carry=1 -> 0x00+1=0x01, checksum=~0x01=0xFE
        feed_and_check(8'h01, 8'hFE, "carry wrap FF+01");

        // Test 7: Reset and add 0x80 twice
        rst = 1; @(posedge clk); #1; rst = 0;
        // accum=0+0x80=0x80
        feed_and_check(8'h80, 8'h7F, "add 80");
        // accum=0x80+0x80=0x100, carry->0x01
        feed_and_check(8'h80, 8'hFE, "carry wrap 80+80");

        // Test 8: Reset and sequential add with reference model
        rst = 1; @(posedge clk); #1; rst = 0;
        running_accum = 8'd0;
        for (i = 1; i <= 20; i = i + 1) begin
            running_accum = oc_add(running_accum, i[7:0]);
            feed_and_check(i[7:0], ~running_accum, "sequential add");
        end

        // Test 9: Reset, add 0x00 (should not change)
        rst = 1; @(posedge clk); #1; rst = 0;
        feed_and_check(8'h00, 8'hFF, "add zero");

        // Test 10: Larger sequential test
        rst = 1; @(posedge clk); #1; rst = 0;
        running_accum = 8'd0;
        for (i = 0; i < 50; i = i + 1) begin
            running_accum = oc_add(running_accum, (i * 7 + 3) & 8'hFF);
            feed_and_check((i * 7 + 3) & 8'hFF, ~running_accum, "stress test");
        end

        // Test 11: All-FF accumulation
        rst = 1; @(posedge clk); #1; rst = 0;
        running_accum = 8'd0;
        for (i = 0; i < 10; i = i + 1) begin
            running_accum = oc_add(running_accum, 8'hFF);
            feed_and_check(8'hFF, ~running_accum, "repeated FF");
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

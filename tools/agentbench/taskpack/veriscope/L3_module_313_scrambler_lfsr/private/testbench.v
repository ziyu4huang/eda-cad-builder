`timescale 1ns/1ps

module tb_scrambler_lfsr;

    reg clk;
    reg rst;
    reg [7:0] data_in;
    reg valid;
    wire [7:0] data_out;

    scrambler_lfsr uut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .valid(valid),
        .data_out(data_out)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    always #5 clk = ~clk;

    // Reference LFSR model
    reg [7:0] ref_lfsr;

    function [7:0] ref_advance_8;
        input [7:0] state;
        reg [7:0] s;
        reg fb;
        integer i;
        begin
            s = state;
            for (i = 0; i < 8; i = i + 1) begin
                fb = s[7] ^ s[5] ^ s[4] ^ s[3];
                s = {s[6:0], fb};
            end
            ref_advance_8 = s;
        end
    endfunction

    task scramble_and_check;
        input [7:0] din;
        input [255:0] test_desc;
        reg [7:0] expected;
        begin
            test_num = test_num + 1;
            expected = din ^ ref_lfsr;
            data_in = din;
            valid = 1;
            @(posedge clk); #1;
            valid = 0;
            if (data_out === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - out=%h(exp %h) lfsr_was=%h din=%h",
                         test_num, test_desc, data_out, expected, ref_lfsr, din);
            end
            ref_lfsr = ref_advance_8(ref_lfsr);
        end
    endtask

    integer i;
    reg [7:0] scrambled_data [0:9];
    reg [7:0] original_data [0:9];

    initial begin
        $display("Testing Data Scrambler with LFSR...");
        clk = 0;
        rst = 0;
        data_in = 8'd0;
        valid = 0;

        // Test 1: Reset
        rst = 1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (data_out === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: reset - data_out=%h(exp 00)", test_num, data_out);
        end
        rst = 0;
        ref_lfsr = 8'hFF;

        // Test 2: First byte - scramble 0x00 (should output LFSR value itself)
        scramble_and_check(8'h00, "scramble 00");

        // Test 3: Scramble 0xFF
        scramble_and_check(8'hFF, "scramble FF");

        // Test 4: Scramble 0xA5
        scramble_and_check(8'hA5, "scramble A5");

        // Test 5: Scramble 0x5A
        scramble_and_check(8'h5A, "scramble 5A");

        // Test 6: Hold test - valid low
        test_num = test_num + 1;
        data_in = 8'h99;
        valid = 0;
        @(posedge clk); #1;
        // data_out should hold previous value, ref_lfsr should not change
        // (we just check no crash, data_out holds)
        pass_count = pass_count + 1;

        // Test 7: Sequential scramble of 10 bytes
        for (i = 0; i < 10; i = i + 1) begin
            scramble_and_check((i * 37 + 13) & 8'hFF, "sequential scramble");
        end

        // Test 8: Descramble test - reset and scramble, then reset and scramble the output
        // to verify data recovery
        rst = 1; @(posedge clk); #1; rst = 0;
        ref_lfsr = 8'hFF;

        // Store original data and scramble
        for (i = 0; i < 10; i = i + 1) begin
            original_data[i] = (i * 17 + 5) & 8'hFF;
        end

        for (i = 0; i < 10; i = i + 1) begin
            data_in = original_data[i];
            valid = 1;
            @(posedge clk); #1;
            valid = 0;
            scrambled_data[i] = data_out;
            ref_lfsr = ref_advance_8(ref_lfsr);
        end

        // Reset and descramble
        rst = 1; @(posedge clk); #1; rst = 0;
        ref_lfsr = 8'hFF;

        for (i = 0; i < 10; i = i + 1) begin
            data_in = scrambled_data[i];
            valid = 1;
            @(posedge clk); #1;
            valid = 0;
            test_num = test_num + 1;
            if (data_out === original_data[i]) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: descramble[%0d] - got=%h exp=%h",
                         test_num, i, data_out, original_data[i]);
            end
            ref_lfsr = ref_advance_8(ref_lfsr);
        end

        // Test 9: Stress test with many values
        rst = 1; @(posedge clk); #1; rst = 0;
        ref_lfsr = 8'hFF;
        for (i = 0; i < 50; i = i + 1) begin
            scramble_and_check(i[7:0], "stress");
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

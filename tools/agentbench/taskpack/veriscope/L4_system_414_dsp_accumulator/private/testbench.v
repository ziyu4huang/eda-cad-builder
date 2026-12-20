`timescale 1ns/1ps

module tb_dsp_acc;

    reg clk, rst;
    reg signed [15:0] data_in;
    reg valid_in;
    reg [1:0] acc_mode;
    wire signed [31:0] acc_out;
    wire overflow;
    wire valid_out;

    dsp_acc uut (
        .clk(clk), .rst(rst),
        .data_in(data_in), .valid_in(valid_in), .acc_mode(acc_mode),
        .acc_out(acc_out), .overflow(overflow), .valid_out(valid_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input signed [31:0] exp_acc;
        input exp_overflow;
        input exp_valid;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (acc_out !== exp_acc || overflow !== exp_overflow || valid_out !== exp_valid) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  acc_out=%0d (exp %0d) overflow=%b (exp %b) valid=%b (exp %b)",
                         acc_out, exp_acc, overflow, exp_overflow, valid_out, exp_valid);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing DSP Accumulator...");

        rst = 1; data_in = 0; valid_in = 0; acc_mode = 2'b00;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // Test 1: Initial state after reset
        @(posedge clk); #1;
        check(32'sd0, 1'b0, 1'b0, "Initial state");

        // Test 2: LOAD 100
        data_in = 16'sd100; valid_in = 1; acc_mode = 2'b11;
        @(posedge clk); #1;
        check(32'sd100, 1'b0, 1'b1, "LOAD 100");

        // Test 3: ADD 200 -> 300
        data_in = 16'sd200; acc_mode = 2'b00;
        @(posedge clk); #1;
        check(32'sd300, 1'b0, 1'b1, "ADD 200 -> 300");

        // Test 4: SUB 50 -> 250
        data_in = 16'sd50; acc_mode = 2'b01;
        @(posedge clk); #1;
        check(32'sd250, 1'b0, 1'b1, "SUB 50 -> 250");

        // Test 5: ADD negative -> 250 + (-300) = -50
        data_in = -16'sd300; acc_mode = 2'b00;
        @(posedge clk); #1;
        check(-32'sd50, 1'b0, 1'b1, "ADD -300 -> -50");

        // Test 6: SUB negative -> -50 - (-100) = 50
        data_in = -16'sd100; acc_mode = 2'b01;
        @(posedge clk); #1;
        check(32'sd50, 1'b0, 1'b1, "SUB -100 -> 50");

        // Test 7: CLEAR
        acc_mode = 2'b10;
        @(posedge clk); #1;
        check(32'sd0, 1'b0, 1'b1, "CLEAR");

        // Test 8: LOAD negative
        data_in = -16'sd1000; acc_mode = 2'b11;
        @(posedge clk); #1;
        check(-32'sd1000, 1'b0, 1'b1, "LOAD -1000");

        // Test 9: valid_in=0, should hold value
        valid_in = 0;
        @(posedge clk); #1;
        check(-32'sd1000, 1'b0, 1'b0, "valid_in=0, hold value");

        // Test 10: Positive saturation test
        // Load max positive 16-bit: 32767
        valid_in = 1; data_in = 16'sd32767; acc_mode = 2'b11;
        @(posedge clk); #1;
        check(32'sd32767, 1'b0, 1'b1, "LOAD 32767");

        // Keep adding 32767 many times to approach max
        acc_mode = 2'b00;
        data_in = 16'sd32767;
        // 32767 + 32767 = 65534
        @(posedge clk); #1;
        check(32'sd65534, 1'b0, 1'b1, "ADD 32767 -> 65534");

        // Now load a large value close to max
        data_in = 16'sd32767; acc_mode = 2'b11;
        @(posedge clk); #1;
        // Load 0x7FFFFF00 by repeated adds from a large starting point
        // Instead, let's test saturation more directly by loading max-1 and adding
        // We can't load > 16-bit directly, so let's build up
        // Load 32767 and keep adding
        acc_mode = 2'b11; data_in = 16'sd32767;
        @(posedge clk); #1;

        // Now let's do many adds to get close to overflow
        // Each add is +32767. We need ~65536 adds to overflow.
        // That's too many. Instead, test with known boundary.
        // Load 0x7FFF_0000 indirectly: not possible with 16-bit input.
        // Strategy: test that overflow is detected properly.
        // Load max 16-bit, then add repeatedly
        acc_mode = 2'b10; // CLEAR
        @(posedge clk); #1;

        // Load 0x7FFF_FFF0 by loading and adding
        // Actually, let's just load 32767 and add 32767 repeatedly until we overflow
        // After 65537 additions of 32767 we'd overflow. Too slow.
        // Better approach: Load -1 (0xFFFFFFFF), then subtract 32767 to go negative
        // then subtract 32767 again to see saturation

        // Test positive overflow:
        // Load 32767, then keep adding 32767
        // After N additions, acc = 32767 * (N+1). Overflow at 32767*(N+1) > 2^31-1
        // 2^31-1 / 32767 = 65538. Way too many cycles.
        // Let's use a creative approach:
        // Load -1, subtract 1 => -2, that won't overflow
        // Load 2147483647 is not possible with 16 bits

        // Simpler: test overflow with negative saturation
        // Load -32768, keep subtracting 32767
        acc_mode = 2'b11; data_in = -16'sd32768;
        @(posedge clk); #1;
        check(-32'sd32768, 1'b0, 1'b1, "LOAD -32768");

        // Subtract 32767 many times
        acc_mode = 2'b01; data_in = 16'sd32767;
        // -32768 - 32767 = -65535
        @(posedge clk); #1;
        check(-32'sd65535, 1'b0, 1'b1, "SUB 32767 -> -65535");

        // Use LOAD to set up near positive max
        // Load 32767 then rapid adds
        acc_mode = 2'b11; data_in = 16'sd32767;
        @(posedge clk); #1;

        // Add 32767: 65534
        acc_mode = 2'b00; data_in = 16'sd32767;
        @(posedge clk); #1;
        // 98301
        @(posedge clk); #1;
        // Keep going - we need a faster approach
        // Let's just verify the saturation logic by checking the mechanism
        // works - load a specific value, do one more add

        // Clear and use a different approach: subtraction overflow
        acc_mode = 2'b10;
        @(posedge clk); #1;

        // Load -32768
        acc_mode = 2'b11; data_in = 16'sh8000; // -32768
        @(posedge clk); #1;
        check(-32'sd32768, 1'b0, 1'b1, "LOAD -32768 for overflow test");

        // Now repeatedly subtract max positive to drive towards negative overflow
        // Each subtract of 32767 subtracts that. To reach -2^31 from -32768:
        // need (-2^31 + 32768) / 32767 ~= 65535 iterations. Still too many.

        // Simplify: just verify basic add/sub/load/clear with small values,
        // and test that overflow flag is sticky and cleared by CLEAR/LOAD.
        // We'll simulate overflow by verifying the flag logic.

        // Actually, we can test overflow easily by loading to near-boundary
        // using multiple adds in fewer steps:
        // 32767 * 2 = 65534, then * 2 = not possible with add...
        // OR: We accept we can't easily reach 2^31 with 16-bit inputs in reasonable cycles.
        // BUT: we can subtract from 0 with -32768 repeatedly!
        // 0 + (-32768) = -32768. We'd need 65536 adds of -32768 to overflow.
        // Still too many.

        // The best way: test with acc near boundary. We can't load > 16 bits,
        // but we can add many times in a tight loop.
        // Let's just do ~70000 rapid adds of 32767 to force positive overflow.
        // At 10ns per clock, 70000 clocks = 700us. Should be fine within timeout.

        acc_mode = 2'b10; // CLEAR
        @(posedge clk); #1;

        acc_mode = 2'b11; data_in = 16'sd32767; // LOAD
        @(posedge clk); #1;

        // Rapid adds
        acc_mode = 2'b00; data_in = 16'sd32767;

        // Do 65536 adds (should overflow around 65538th value)
        // 32767 * 65538 = 2,147,516,046 > 2,147,483,647
        repeat (65538) begin
            @(posedge clk); #1;
        end

        // Should be saturated now
        test_num = test_num + 1;
        if (acc_out === 32'sh7FFFFFFF && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Positive saturation: acc_out=%h (exp 7FFFFFFF) overflow=%b (exp 1)",
                     test_num, acc_out, overflow);
        end

        // Test: overflow flag is sticky
        valid_in = 0;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Overflow flag sticky", test_num);
        end

        // Test: CLEAR clears overflow
        valid_in = 1; acc_mode = 2'b10;
        @(posedge clk); #1;
        check(32'sd0, 1'b0, 1'b1, "CLEAR clears overflow");

        // Test negative saturation
        acc_mode = 2'b11; data_in = -16'sd32768; // LOAD -32768
        @(posedge clk); #1;
        acc_mode = 2'b00; data_in = -16'sd32768; // ADD -32768 repeatedly
        repeat (65538) begin
            @(posedge clk); #1;
        end

        test_num = test_num + 1;
        if (acc_out === 32'sh80000000 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Negative saturation: acc_out=%h (exp 80000000) overflow=%b (exp 1)",
                     test_num, acc_out, overflow);
        end

        // Test: LOAD clears overflow
        acc_mode = 2'b11; data_in = 16'sd42;
        @(posedge clk); #1;
        check(32'sd42, 1'b0, 1'b1, "LOAD clears overflow");

        // Test: Reset
        rst = 1;
        @(posedge clk); #1;
        check(32'sd0, 1'b0, 1'b0, "Reset");
        rst = 0;

        @(posedge clk); #1;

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

    initial begin
        #20000000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

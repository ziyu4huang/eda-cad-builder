`timescale 1ns/1ps

module tb_pattern_lock;

    reg clk, rst;
    reg [1:0] key_in;
    wire unlocked;

    pattern_lock uut(.clk(clk), .rst(rst), .key_in(key_in), .unlocked(unlocked));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task apply_key(input [1:0] key);
        begin
            key_in = key;
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        // Reset
        rst = 1; key_in = 2'b00;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // After reset, unlocked should be 0
        if (unlocked === 1'b0) begin
            $display("[PASS] unlocked=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: unlocked=%b, expected 0", unlocked);
            fail_count = fail_count + 1;
        end

        // Test wrong first key
        apply_key(2'b10); // wrong
        if (unlocked === 1'b0) begin
            $display("[PASS] unlocked=0 after wrong first key (10)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b after wrong first key, expected 0", unlocked);
            fail_count = fail_count + 1;
        end

        // Test correct first key, then wrong second key
        apply_key(2'b01); // correct first key -> KEY1_OK
        if (unlocked === 1'b0) begin
            $display("[PASS] unlocked=0 after correct first key (01)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b, expected 0", unlocked);
            fail_count = fail_count + 1;
        end

        apply_key(2'b11); // wrong second key -> back to LOCKED
        if (unlocked === 1'b0) begin
            $display("[PASS] unlocked=0 after wrong second key (11)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b after wrong 2nd key, expected 0", unlocked);
            fail_count = fail_count + 1;
        end

        // Test correct first two keys, then wrong third key
        apply_key(2'b01); // correct 1st -> KEY1_OK
        apply_key(2'b10); // correct 2nd -> KEY2_OK
        if (unlocked === 1'b0) begin
            $display("[PASS] unlocked=0 after correct first two keys");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b after 2 correct keys, expected 0", unlocked);
            fail_count = fail_count + 1;
        end

        apply_key(2'b01); // wrong third key -> back to LOCKED (but 01 is key1, so goes to KEY1_OK)
        if (unlocked === 1'b0) begin
            $display("[PASS] unlocked=0 after wrong third key (01)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b after wrong 3rd key, expected 0", unlocked);
            fail_count = fail_count + 1;
        end

        // Now enter the full correct sequence: 01, 10, 11
        // We are currently in LOCKED (wrong key sent us back)
        // But we might be in KEY1_OK since the wrong 3rd key was 01...
        // From KEY2_OK + key=01 -> LOCKED (since 01 != 11)
        // So we are in LOCKED now.
        apply_key(2'b01); // -> KEY1_OK
        apply_key(2'b10); // -> KEY2_OK
        apply_key(2'b11); // -> OPEN
        if (unlocked === 1'b1) begin
            $display("[PASS] unlocked=1 after correct sequence 01,10,11");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b after correct sequence, expected 1", unlocked);
            fail_count = fail_count + 1;
        end

        // Verify unlocked stays high without reset
        apply_key(2'b00);
        if (unlocked === 1'b1) begin
            $display("[PASS] unlocked=1 stays high (cycle 1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b, expected 1 (should stay)", unlocked);
            fail_count = fail_count + 1;
        end

        apply_key(2'b10);
        if (unlocked === 1'b1) begin
            $display("[PASS] unlocked=1 stays high (cycle 2)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b, expected 1 (should stay)", unlocked);
            fail_count = fail_count + 1;
        end

        // Now reset and verify lock engages
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        if (unlocked === 1'b0) begin
            $display("[PASS] unlocked=0 after reset from OPEN");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b after reset, expected 0", unlocked);
            fail_count = fail_count + 1;
        end

        // Verify correct sequence works again after reset
        apply_key(2'b01);
        apply_key(2'b10);
        apply_key(2'b11);
        if (unlocked === 1'b1) begin
            $display("[PASS] unlocked=1 after second correct sequence");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b, expected 1", unlocked);
            fail_count = fail_count + 1;
        end

        // Test all zeros don't unlock
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        apply_key(2'b00);
        apply_key(2'b00);
        apply_key(2'b00);
        if (unlocked === 1'b0) begin
            $display("[PASS] unlocked=0 with all-zero keys");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] unlocked=%b with all-zero keys, expected 0", unlocked);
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

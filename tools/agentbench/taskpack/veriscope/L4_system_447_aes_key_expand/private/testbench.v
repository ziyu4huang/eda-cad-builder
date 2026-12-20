`timescale 1ns/1ps

module tb_aes_key_expand;

    reg clk, rst;
    reg [127:0] key_in;
    reg start;
    wire [127:0] round_key;
    wire [3:0] round_num;
    wire key_valid;
    wire done;

    aes_key_expand uut (
        .clk(clk), .rst(rst),
        .key_in(key_in), .start(start),
        .round_key(round_key), .round_num(round_num),
        .key_valid(key_valid), .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_round_key;
        input [3:0] exp_round;
        input [127:0] exp_key;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (key_valid === 1'b1 && round_num === exp_round && round_key === exp_key) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, test_desc);
                $display("  valid=%b, round=%0d (exp %0d)", key_valid, round_num, exp_round);
                $display("  key=0x%032h", round_key);
                $display("  exp=0x%032h", exp_key);
            end
        end
    endtask

    // Known test vector: AES-128 key = 0x000102030405060708090a0b0c0d0e0f
    // NIST FIPS 197 Appendix A.1 key expansion
    // Round 0:  00010203 04050607 08090a0b 0c0d0e0f
    // Round 1:  d6aa74fd d2af72fa daa678f1 d6ab76fe
    // Round 2:  b692cf0b 643dbdf1 be9bc500 6830b3fe
    // Round 3:  b6ff744e d2c2c9bf 6c590cbf 0469bf41
    // Round 4:  47f7f7bc 95353e03 f96c32bc fd058dfd
    // Round 5:  3caaa3e8 a99f9deb 50f3af57 adf622aa
    // Round 6:  5e390f7d f7a69296 a7553dc1 0aa31f6b
    // Round 7:  14f9701a e35fe28c 440adf4d 4ea9c026
    // Round 8:  47438735 a41c65b9 e016baf4 aebf7ad2
    // Round 9:  549932d1 f0855768 1093ed9c be2c974e
    // Round 10: 13111d7f e3944a17 f307a78b 4d2b30c5

    initial begin
        $display("Testing AES-128 Key Expansion...");

        // Initialize
        rst = 1; start = 0;
        key_in = 128'h000102030405060708090a0b0c0d0e0f;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        test_num = test_num + 1;
        if (key_valid === 1'b0 && done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - valid=%b done=%b", test_num, key_valid, done);
        end

        rst = 0;
        @(posedge clk); #1;

        // Start key expansion
        start = 1;
        @(posedge clk); #1;
        start = 0;

        // Round 0: original key
        check_round_key(4'd0, 128'h000102030405060708090a0b0c0d0e0f, "Round 0");

        @(posedge clk); #1;
        // Round 1
        check_round_key(4'd1, 128'hd6aa74fdd2af72fadaa678f1d6ab76fe, "Round 1");

        @(posedge clk); #1;
        // Round 2
        check_round_key(4'd2, 128'hb692cf0b643dbdf1be9bc5006830b3fe, "Round 2");

        @(posedge clk); #1;
        // Round 3
        check_round_key(4'd3, 128'hb6ff744ed2c2c9bf6c590cbf0469bf41, "Round 3");

        @(posedge clk); #1;
        // Round 4
        check_round_key(4'd4, 128'h47f7f7bc95353e03f96c32bcfd058dfd, "Round 4");

        @(posedge clk); #1;
        // Round 5
        check_round_key(4'd5, 128'h3caaa3e8a99f9deb50f3af57adf622aa, "Round 5");

        @(posedge clk); #1;
        // Round 6
        check_round_key(4'd6, 128'h5e390f7df7a69296a7553dc10aa31f6b, "Round 6");

        @(posedge clk); #1;
        // Round 7
        check_round_key(4'd7, 128'h14f9701ae35fe28c440adf4d4ea9c026, "Round 7");

        @(posedge clk); #1;
        // Round 8
        check_round_key(4'd8, 128'h47438735a41c65b9e016baf4aebf7ad2, "Round 8");

        @(posedge clk); #1;
        // Round 9
        check_round_key(4'd9, 128'h549932d1f08557681093ed9cbe2c974e, "Round 9");

        @(posedge clk); #1;
        // Round 10
        check_round_key(4'd10, 128'h13111d7fe3944a17f307a78b4d2b30c5, "Round 10");

        @(posedge clk); #1;
        // Done signal
        test_num = test_num + 1;
        if (done === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Done signal not asserted", test_num);
        end

        @(posedge clk); #1;
        // After done, should be idle
        test_num = test_num + 1;
        if (done === 1'b0 && key_valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Should be idle after done", test_num);
        end

        // Test 2: Second key - all zeros
        // Key = 0x00000000000000000000000000000000
        // Round 0: 00000000 00000000 00000000 00000000
        // Round 1: 62636363 62636363 62636363 62636363
        // Round 2: 9b9898c9 f9fbfbaa 9b9898c9 f9fbfbaa
        key_in = 128'h00000000000000000000000000000000;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        check_round_key(4'd0, 128'h00000000000000000000000000000000, "Key2 Round 0");
        @(posedge clk); #1;
        check_round_key(4'd1, 128'h62636363626363636263636362636363, "Key2 Round 1");
        @(posedge clk); #1;
        check_round_key(4'd2, 128'h9b9898c9f9fbfbaa9b9898c9f9fbfbaa, "Key2 Round 2");

        // Let remaining rounds complete
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test reset during expansion
        key_in = 128'h000102030405060708090a0b0c0d0e0f;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        // Reset mid-expansion
        rst = 1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (key_valid === 1'b0 && done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset during expansion - valid=%b done=%b",
                     test_num, key_valid, done);
        end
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

    // Timeout
    initial begin
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

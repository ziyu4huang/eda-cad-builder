`timescale 1ns/1ps

module tb_xtea_engine;

    reg clk;
    reg rst;
    reg start;
    reg encrypt;
    reg [127:0] key;
    reg [63:0] data_in;
    wire [63:0] data_out;
    wire done;

    xtea_engine uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .encrypt(encrypt),
        .key(key),
        .data_in(data_in),
        .data_out(data_out),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    reg [63:0] encrypted_result;

    task check_done;
        input [63:0] expected;
        input [255:0] desc;
        integer timeout;
        begin
            timeout = 0;
            while (!done && timeout < 100) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
            test_num = test_num + 1;
            if (!done) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - timeout waiting for done", test_num, desc);
            end else if (data_out === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - data_out=%h (exp %h)", test_num, desc, data_out, expected);
            end
        end
    endtask

    task wait_for_done;
        integer timeout;
        begin
            timeout = 0;
            while (!done && timeout < 100) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
        end
    endtask

    initial begin
        $display("Testing XTEA Engine...");

        rst = 1; start = 0; encrypt = 1;
        key = 128'd0; data_in = 64'd0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        test_num = test_num + 1;
        if (done === 1'b0 && data_out === 64'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - done=%b, data_out=%h", test_num, done, data_out);
        end

        rst = 0;
        @(posedge clk); #1;

        // Test 1: Encrypt all zeros with all-zero key
        // Then decrypt the result and verify we get back zeros
        encrypt = 1;
        key = 128'd0;
        data_in = 64'd0;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_for_done;
        encrypted_result = data_out;

        // The encrypted value should be non-zero (encryption scrambles data)
        test_num = test_num + 1;
        if (data_out !== 64'd0 && done === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Encrypt zeros - result should be non-zero, got %h", test_num, data_out);
        end

        @(posedge clk); #1;

        // done should deassert
        test_num = test_num + 1;
        if (done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: done should deassert after 1 cycle", test_num);
        end

        // Test 2: Decrypt the encrypted result - should get back zeros
        encrypt = 0;
        key = 128'd0;
        data_in = encrypted_result;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        check_done(64'd0, "Decrypt(Encrypt(0,key=0),key=0) = 0");

        @(posedge clk); #1;

        // Test 3: Encrypt with a specific key
        encrypt = 1;
        key = {32'h03020100, 32'h07060504, 32'h0B0A0908, 32'h0F0E0D0C};
        data_in = {32'h02, 32'h01}; // v0=1, v1=2
        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_for_done;
        encrypted_result = data_out;

        // Verify it's different from plaintext
        test_num = test_num + 1;
        if (data_out !== {32'h02, 32'h01}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Encrypted output should differ from input", test_num);
        end

        @(posedge clk); #1;

        // Test 4: Decrypt back
        encrypt = 0;
        data_in = encrypted_result;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        check_done({32'h02, 32'h01}, "Decrypt recovers original {v1=2,v0=1}");

        @(posedge clk); #1;

        // Test 5: Different plaintext
        encrypt = 1;
        key = 128'hDEADBEEF_CAFEBABE_12345678_9ABCDEF0;
        data_in = 64'hFEDCBA9876543210;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_for_done;
        encrypted_result = data_out;

        @(posedge clk); #1;

        // Decrypt
        encrypt = 0;
        data_in = encrypted_result;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        check_done(64'hFEDCBA9876543210, "Roundtrip: FEDCBA9876543210");

        @(posedge clk); #1;

        // Test 6: Encrypt same data with different key should produce different result
        encrypt = 1;
        key = 128'd1;
        data_in = 64'd0;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_for_done;

        test_num = test_num + 1;
        begin : diff_key_block
            reg [63:0] result_key1;
            result_key1 = data_out;

            @(posedge clk); #1;

            key = 128'd2;
            data_in = 64'd0;
            start = 1;
            @(posedge clk); #1;
            start = 0;

            wait_for_done;

            if (data_out !== result_key1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Different keys should produce different ciphertext", test_num);
            end
        end

        @(posedge clk); #1;

        // Test 7: data_out holds value until next operation
        test_num = test_num + 1;
        begin : hold_block
            reg [63:0] prev_out;
            prev_out = data_out;
            @(posedge clk); #1;
            @(posedge clk); #1;
            if (data_out === prev_out) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: data_out should hold value", test_num);
            end
        end

        // Test 8: All-ones key and data
        encrypt = 1;
        key = 128'hFFFFFFFF_FFFFFFFF_FFFFFFFF_FFFFFFFF;
        data_in = 64'hFFFFFFFF_FFFFFFFF;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_for_done;
        encrypted_result = data_out;

        @(posedge clk); #1;

        encrypt = 0;
        data_in = encrypted_result;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        check_done(64'hFFFFFFFF_FFFFFFFF, "Roundtrip: all-ones");

        @(posedge clk); #1;

        // Test 9: Operation takes exactly 32+1+1 = 34 cycles (32 rounds + start + finish)
        encrypt = 1;
        key = 128'd0;
        data_in = 64'h0000000100000002;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        begin : cycle_count_block
            integer cycles;
            cycles = 0;
            while (!done && cycles < 100) begin
                @(posedge clk); #1;
                cycles = cycles + 1;
            end
            test_num = test_num + 1;
            // 32 RUNNING cycles + 1 FINISH cycle = 33 cycles from start deassert to done
            if (cycles == 33) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Expected 33 cycles to done, got %0d", test_num, cycles);
            end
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

    // Timeout
    initial begin
        #200000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

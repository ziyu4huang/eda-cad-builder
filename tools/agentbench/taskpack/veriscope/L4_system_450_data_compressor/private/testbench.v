`timescale 1ns/1ps

module tb_lz_compress;

    reg clk, rst;
    reg [7:0] data_in;
    reg valid_in;
    reg start;
    reg [7:0] length;
    wire [15:0] compressed_out;
    wire compressed_valid;
    wire done;

    lz_compress uut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .valid_in(valid_in),
        .start(start),
        .length(length),
        .compressed_out(compressed_out),
        .compressed_valid(compressed_valid),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Storage for tokens
    reg [15:0] tokens [0:63];
    integer token_count;

    task feed_byte;
        input [7:0] b;
        begin
            data_in = b;
            valid_in = 1;
            @(posedge clk); #1;
            valid_in = 0;
        end
    endtask

    task wait_done;
        integer timeout;
        begin
            timeout = 0;
            while (!done && timeout < 2000) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
        end
    endtask

    task collect_tokens;
        // Collect all compressed_valid tokens until done
        integer timeout;
        begin
            token_count = 0;
            timeout = 0;
            while (!done && timeout < 2000) begin
                if (compressed_valid) begin
                    tokens[token_count] = compressed_out;
                    token_count = token_count + 1;
                end
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
            // Check one more cycle for valid at done
            if (compressed_valid) begin
                tokens[token_count] = compressed_out;
                token_count = token_count + 1;
            end
        end
    endtask

    integer idx;

    initial begin
        $display("Testing LZ77-Style Data Compressor...");

        rst = 1; start = 0; valid_in = 0; data_in = 8'd0; length = 8'd0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: Reset state
        test_num = test_num + 1;
        if (compressed_valid === 1'b0 && done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - compressed_valid=%b, done=%b", test_num, compressed_valid, done);
        end

        rst = 0;
        @(posedge clk); #1;

        // Test 2: Compress 4 unique bytes - all should be literals
        start = 1;
        length = 8'd4;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;

        feed_byte(8'hAA);
        feed_byte(8'hBB);
        feed_byte(8'hCC);
        feed_byte(8'hDD);

        collect_tokens;

        test_num = test_num + 1;
        // First token should be literal 0xAA
        if (token_count >= 1 && tokens[0] == {1'b0, 7'd0, 8'hAA}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: First literal should be 00AA, got %h (count=%0d)", test_num, tokens[0], token_count);
        end

        test_num = test_num + 1;
        if (token_count >= 4) begin
            // All 4 should be literals for unique data
            if (tokens[0] == 16'h00AA && tokens[1] == 16'h00BB &&
                tokens[2] == 16'h00CC && tokens[3] == 16'h00DD) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Expected 4 literals (00AA,00BB,00CC,00DD), got %h,%h,%h,%h",
                    test_num, tokens[0], tokens[1], tokens[2], tokens[3]);
            end
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Expected 4 tokens, got %0d", test_num, token_count);
        end

        // Wait for done
        wait_done;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 3: Compress repeated bytes (AAAA) - first literal, rest should match
        start = 1;
        length = 8'd4;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;

        feed_byte(8'hAA);
        feed_byte(8'hAA);
        feed_byte(8'hAA);
        feed_byte(8'hAA);

        collect_tokens;

        test_num = test_num + 1;
        // First byte is literal (no history yet), rest should form a match
        // First: literal AA (no history)
        // Then history has [AA]. Next 3 bytes (AA,AA,AA) should match with offset=1, len=3
        // So we expect: token[0]=literal AA, token[1]=match(offset=1,len=3)
        if (token_count == 2) begin
            if (tokens[0] == 16'h00AA) begin
                // Match token: {1,000, offset=0001, len=00000011} = 1_000_0001_00000011 = 0x8103
                if (tokens[1] == 16'h8103) begin
                    pass_count = pass_count + 1;
                end else begin
                    fail_count = fail_count + 1;
                    $display("[FAIL] Test %0d: Match token expected 8103, got %h", test_num, tokens[1]);
                end
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: First token expected 00AA, got %h", test_num, tokens[0]);
            end
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Expected 2 tokens for AAAA, got %0d", test_num, token_count);
            for (idx = 0; idx < token_count; idx = idx + 1)
                $display("  token[%0d] = %h", idx, tokens[idx]);
        end

        wait_done;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 4: Done signal asserts for exactly 1 cycle
        start = 1;
        length = 8'd1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;

        feed_byte(8'h55);
        collect_tokens;
        wait_done;

        test_num = test_num + 1;
        // done should be high now (or just was)
        @(posedge clk); #1;
        if (done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: done should deassert after 1 cycle", test_num);
        end

        @(posedge clk); #1;

        // Test 5: Two-byte repeated pattern ABAB
        start = 1;
        length = 8'd6;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;

        feed_byte(8'h41); // A
        feed_byte(8'h42); // B
        feed_byte(8'h41); // A
        feed_byte(8'h42); // B
        feed_byte(8'h41); // A
        feed_byte(8'h42); // B

        collect_tokens;
        wait_done;

        test_num = test_num + 1;
        // First two bytes: literals A, B (no history for first, B not in history for second)
        // After that history = [B, A]. Next: A matches at offset 2, B matches at offset 2.
        // ABAB match at offset 2 with len 4 (self-referencing)
        // So: lit(A), lit(B), match(offset=2, len=4)
        if (token_count == 3) begin
            if (tokens[0] == 16'h0041 && tokens[1] == 16'h0042) begin
                // match token: {1,000,0010,00000100} = 0x8204
                if (tokens[2] == 16'h8204) begin
                    pass_count = pass_count + 1;
                end else begin
                    fail_count = fail_count + 1;
                    $display("[FAIL] Test %0d: ABAB match token expected 8204, got %h", test_num, tokens[2]);
                end
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: ABAB first tokens expected 0041,0042 got %h,%h", test_num, tokens[0], tokens[1]);
            end
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Expected 3 tokens for ABABAB, got %0d", test_num, token_count);
            for (idx = 0; idx < token_count; idx = idx + 1)
                $display("  token[%0d] = %h", idx, tokens[idx]);
        end

        @(posedge clk); #1;

        // Test 6: Single byte compression
        start = 1;
        length = 8'd1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;

        feed_byte(8'hFF);
        collect_tokens;
        wait_done;

        test_num = test_num + 1;
        if (token_count == 1 && tokens[0] == 16'h00FF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Single byte expected literal 00FF, got count=%0d token=%h", test_num, token_count, tokens[0]);
        end

        @(posedge clk); #1;

        // Test 7: Verify literal token format (bit 15 = 0)
        test_num = test_num + 1;
        // Already tested above, but verify explicitly
        if (tokens[0][15] == 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Literal token bit[15] should be 0", test_num);
        end

        @(posedge clk); #1;

        // Test 8: Compress 2 identical bytes
        start = 1;
        length = 8'd2;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;

        feed_byte(8'h33);
        feed_byte(8'h33);
        collect_tokens;
        wait_done;

        test_num = test_num + 1;
        // First: literal 0x33. Second: matches history[0] but min match is 2.
        // Only 1 byte remains so match len would be 1 which is < 2.
        // So both should be literals.
        if (token_count == 2 && tokens[0] == 16'h0033 && tokens[1] == 16'h0033) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Two same bytes (min match 2, only 1 avail) expected 2 literals, got count=%0d", test_num, token_count);
            for (idx = 0; idx < token_count; idx = idx + 1)
                $display("  token[%0d] = %h", idx, tokens[idx]);
        end

        @(posedge clk); #1;

        // Test 9: Pattern with match in middle: A B C A B
        start = 1;
        length = 8'd5;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;

        feed_byte(8'h10); // A
        feed_byte(8'h20); // B
        feed_byte(8'h30); // C
        feed_byte(8'h10); // A - matches history[2] (3 bytes back)
        feed_byte(8'h20); // B - extends match

        collect_tokens;
        wait_done;

        test_num = test_num + 1;
        // lit(10), lit(20), lit(30), match(offset=3, len=2)
        // match token: {1,000,0011,00000010} = 0x8302
        if (token_count == 4) begin
            if (tokens[0] == 16'h0010 && tokens[1] == 16'h0020 && tokens[2] == 16'h0030 && tokens[3] == 16'h8302) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: ABC AB expected {0010,0020,0030,8302}, got {%h,%h,%h,%h}",
                    test_num, tokens[0], tokens[1], tokens[2], tokens[3]);
            end
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Expected 4 tokens for ABCAB, got %0d", test_num, token_count);
            for (idx = 0; idx < token_count; idx = idx + 1)
                $display("  token[%0d] = %h", idx, tokens[idx]);
        end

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
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

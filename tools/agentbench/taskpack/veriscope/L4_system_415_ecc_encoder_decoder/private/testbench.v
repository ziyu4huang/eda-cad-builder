`timescale 1ns/1ps

module tb_bch_15_7;

    reg clk, rst;
    reg [6:0] encode_data;
    reg encode_en;
    wire [14:0] codeword_out;
    reg [14:0] decode_in;
    reg decode_en;
    wire [6:0] decoded_data;
    wire decode_valid;
    wire [1:0] error_count;

    bch_15_7 uut (
        .clk(clk), .rst(rst),
        .encode_data(encode_data), .encode_en(encode_en),
        .codeword_out(codeword_out),
        .decode_in(decode_in), .decode_en(decode_en),
        .decoded_data(decoded_data), .decode_valid(decode_valid),
        .error_count(error_count)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i, j;
    reg [14:0] saved_codeword;

    task check_encode;
        input [6:0] exp_data_bits;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            // Check that the upper 7 bits match the data (systematic)
            if (codeword_out[14:8] !== exp_data_bits) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - codeword[14:8]=%b exp %b",
                         test_num, desc, codeword_out[14:8], exp_data_bits);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_decode;
        input [6:0] exp_data;
        input [1:0] exp_err_cnt;
        input exp_valid;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (decoded_data !== exp_data || error_count !== exp_err_cnt || decode_valid !== exp_valid) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  decoded=%b(exp %b) err_cnt=%0d(exp %0d) valid=%b(exp %b)",
                         decoded_data, exp_data, error_count, exp_err_cnt, decode_valid, exp_valid);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing BCH(15,7) Encoder/Decoder...");

        rst = 1; encode_data = 0; encode_en = 0;
        decode_in = 0; decode_en = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Encode data = 7'b0000001
        encode_data = 7'b0000001; encode_en = 1;
        @(posedge clk); #1;
        encode_en = 0;
        check_encode(7'b0000001, "Encode 0000001 systematic");
        saved_codeword = codeword_out;

        // Test 2: Decode the valid codeword - no errors
        decode_in = saved_codeword; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b0000001, 2'd0, 1'b1, "Decode no errors");

        // Test 3: Decode valid should deassert
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (decode_valid === 1'b0) pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: decode_valid should deassert", test_num);
        end

        // Test 4: Encode data = 7'b1010101
        encode_data = 7'b1010101; encode_en = 1;
        @(posedge clk); #1;
        encode_en = 0;
        check_encode(7'b1010101, "Encode 1010101 systematic");
        saved_codeword = codeword_out;

        // Test 5: Decode with no errors
        decode_in = saved_codeword; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b1010101, 2'd0, 1'b1, "Decode 1010101 no errors");

        // Test 6: Inject single bit error (flip bit 0)
        decode_in = saved_codeword ^ 15'b000000000000001; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b1010101, 2'd1, 1'b1, "1-bit error at pos 0");

        // Test 7: Inject single bit error (flip bit 14 - MSB data bit)
        decode_in = saved_codeword ^ 15'b100000000000000; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b1010101, 2'd1, 1'b1, "1-bit error at pos 14");

        // Test 8: Inject single bit error (flip bit 10)
        decode_in = saved_codeword ^ 15'b000010000000000; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b1010101, 2'd1, 1'b1, "1-bit error at pos 10");

        // Test 9: Inject 2-bit error (flip bits 0 and 1)
        decode_in = saved_codeword ^ 15'b000000000000011; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b1010101, 2'd2, 1'b1, "2-bit error at pos 0,1");

        // Test 10: Inject 2-bit error (flip bits 8 and 14)
        decode_in = saved_codeword ^ 15'b100000100000000; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b1010101, 2'd2, 1'b1, "2-bit error at pos 8,14");

        // Test 11: Encode all zeros
        encode_data = 7'b0000000; encode_en = 1;
        @(posedge clk); #1;
        encode_en = 0;
        check_encode(7'b0000000, "Encode all zeros");
        // Codeword should be all zeros
        test_num = test_num + 1;
        if (codeword_out === 15'b0) pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: All-zero data should give all-zero codeword, got %b",
                     test_num, codeword_out);
        end

        // Test 12: Encode all ones
        encode_data = 7'b1111111; encode_en = 1;
        @(posedge clk); #1;
        encode_en = 0;
        check_encode(7'b1111111, "Encode all ones");
        saved_codeword = codeword_out;

        // Test 13: Decode all-ones encoding with no errors
        decode_in = saved_codeword; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b1111111, 2'd0, 1'b1, "Decode all ones no error");

        // Test 14: 2-bit error on all-ones codeword (flip bits 5 and 12)
        decode_in = saved_codeword ^ 15'b001000000100000; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b1111111, 2'd2, 1'b1, "2-bit error on all ones");

        // Test 15: Encode/decode round-trip for all data patterns (spot check)
        // Check data = 42 = 7'b0101010
        encode_data = 7'b0101010; encode_en = 1;
        @(posedge clk); #1;
        encode_en = 0;
        saved_codeword = codeword_out;
        decode_in = saved_codeword; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b0101010, 2'd0, 1'b1, "Round-trip data=42");

        // Test 16: Single bit error in data region (bit 11)
        decode_in = saved_codeword ^ 15'b000100000000000; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        check_decode(7'b0101010, 2'd1, 1'b1, "1-bit error at pos 11 on data=42");

        // Test 17: 3-bit error (BCH t=2 may miscorrect or detect)
        // For t=2 BCH, 3-bit errors can be miscorrected (err_cnt=2) or detected (err_cnt=3)
        decode_in = saved_codeword ^ 15'b000000000000111; decode_en = 1;
        @(posedge clk); #1;
        decode_en = 0;
        test_num = test_num + 1;
        if ((error_count === 2'd3 || error_count === 2'd2) && decode_valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: 3-bit error should be uncorrectable, err_cnt=%0d valid=%b",
                     test_num, error_count, decode_valid);
        end

        // Test 18: Reset clears outputs
        rst = 1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (decode_valid === 1'b0 && decoded_data === 7'b0 && error_count === 2'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset should clear outputs", test_num);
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

    initial begin
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

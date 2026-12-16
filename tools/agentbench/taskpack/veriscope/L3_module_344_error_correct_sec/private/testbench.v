`timescale 1ns/1ps

module tb_sec_hamming_12_8;

    reg  [7:0]  data_in;
    wire [11:0] encoded;
    reg  [11:0] encoded_in;
    wire [7:0]  decoded;
    wire        error_detected;
    wire        error_corrected;

    sec_hamming_12_8 uut (
        .data_in(data_in),
        .encoded(encoded),
        .encoded_in(encoded_in),
        .decoded(decoded),
        .error_detected(error_detected),
        .error_corrected(error_corrected)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_encode;
        input [11:0] exp_encoded;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (encoded === exp_encoded) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - encoded=0x%03h exp 0x%03h",
                         test_num, test_desc, encoded, exp_encoded);
            end
        end
    endtask

    task check_decode;
        input [7:0] exp_decoded;
        input       exp_detected;
        input       exp_corrected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (decoded === exp_decoded && error_detected === exp_detected && error_corrected === exp_corrected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - decoded=0x%02h(exp 0x%02h) det=%b(exp %b) corr=%b(exp %b)",
                         test_num, test_desc, decoded, exp_decoded, error_detected, exp_detected, error_corrected, exp_corrected);
            end
        end
    endtask

    integer i, j;
    reg [11:0] enc_val;

    initial begin
        $display("Testing SEC Hamming(12,8)...");

        // Test 1: Encode 0x00
        data_in = 8'h00;
        #10;
        check_encode(12'h000, "Encode 0x00");

        // Test 2: Encode 0xFF
        data_in = 8'hFF;
        #10;
        // D1-D8 all 1
        // P1 = 1^1^1^1^1 = 1, P2 = 1^1^1^1^1 = 1, P4 = 1^1^1^1 = 0, P8 = 1^1^1^1 = 0
        // Positions: P1=1,P2=1,D1=1,P4=0,D2=1,D3=1,D4=1,P8=0,D5=1,D6=1,D7=1,D8=1
        // encoded = {D8,D7,D6,D5,P8,D4,D3,D2,P4,D1,P2,P1} = 1111_0111_0111 = 0xF77
        check_encode(12'hF77, "Encode 0xFF");

        // Test 3: Encode 0x01
        data_in = 8'h01; // D1=1, rest 0
        #10;
        // P1=D1^D2^D4^D5^D7 = 1^0^0^0^0=1
        // P2=D1^D3^D4^D6^D7 = 1^0^0^0^0=1
        // P4=D2^D3^D4^D8 = 0
        // P8=D5^D6^D7^D8 = 0
        // encoded = {0,0,0,0,0,0,0,0,0,1,1,1} = 0x007
        check_encode(12'h007, "Encode 0x01");

        // Test 4: Encode 0x80
        data_in = 8'h80; // D8=1, rest 0
        #10;
        // P1=0, P2=0, P4=D8=1, P8=D8=1
        // encoded = {1,0,0,0,1,0,0,0,1,0,0,0} = 0x888
        check_encode(12'h888, "Encode 0x80");

        // Test 5: Encode 0xA5
        data_in = 8'hA5;
        #10;
        enc_val = encoded; // Save for decode test

        // Test 6: Decode without error
        encoded_in = enc_val;
        #10;
        check_decode(8'hA5, 1'b0, 1'b0, "Decode 0xA5 no error");

        // Test 7-18: Encode then decode with single-bit errors at each position
        data_in = 8'h5A; // Arbitrary data
        #10;
        enc_val = encoded;

        // Inject error at each bit position and verify correction
        for (i = 0; i < 12; i = i + 1) begin
            encoded_in = enc_val ^ (12'd1 << i);
            #10;
            check_decode(8'h5A, 1'b1, 1'b1, "SEC: error at bit pos");
        end

        // Test: No error decode
        encoded_in = enc_val;
        #10;
        check_decode(8'h5A, 1'b0, 1'b0, "Decode 0x5A no error");

        // Test: Encode 0x00, decode with error
        data_in = 8'h00;
        #10;
        enc_val = encoded;
        encoded_in = enc_val ^ 12'h001; // Flip position 1 (P1)
        #10;
        check_decode(8'h00, 1'b1, 1'b1, "0x00 with P1 error");

        // Test: All data values roundtrip (no errors)
        for (i = 0; i < 256; i = i + 1) begin
            data_in = i[7:0];
            #5;
            encoded_in = encoded;
            #5;
            test_num = test_num + 1;
            if (decoded === i[7:0] && error_detected === 1'b0) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Roundtrip 0x%02h - decoded=0x%02h det=%b",
                         test_num, i[7:0], decoded, error_detected);
            end
        end

        // Test: Multiple data values with single-bit error correction
        for (i = 0; i < 16; i = i + 1) begin
            data_in = (i * 17); // 0x00, 0x11, 0x22, ... 0xFF
            #5;
            enc_val = encoded;
            for (j = 0; j < 12; j = j + 1) begin
                encoded_in = enc_val ^ (12'd1 << j);
                #5;
                test_num = test_num + 1;
                if (decoded === data_in && error_detected === 1'b1 && error_corrected === 1'b1) begin
                    pass_count = pass_count + 1;
                end else begin
                    fail_count = fail_count + 1;
                    $display("[FAIL] Test %0d: SEC data=0x%02h errbit=%0d - decoded=0x%02h det=%b corr=%b",
                             test_num, data_in, j, decoded, error_detected, error_corrected);
                end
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
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

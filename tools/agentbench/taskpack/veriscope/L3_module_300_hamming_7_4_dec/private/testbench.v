`timescale 1ns/1ps

module tb_hamming_7_4_dec;

    reg [6:0] received;
    wire [3:0] data;
    wire error_detected;
    wire error_corrected;

    hamming_7_4_dec uut (
        .received(received),
        .data(data),
        .error_detected(error_detected),
        .error_corrected(error_corrected)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [6:0] t_received;
        input [3:0] exp_data;
        input exp_error_detected;
        input exp_error_corrected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            received = t_received;
            #10;
            if (data === exp_data &&
                error_detected === exp_error_detected &&
                error_corrected === exp_error_corrected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - recv=%b data=%b(exp %b) det=%b(exp %b) cor=%b(exp %b)",
                         test_num, test_desc, t_received,
                         data, exp_data,
                         error_detected, exp_error_detected,
                         error_corrected, exp_error_corrected);
            end
        end
    endtask

    initial begin
        $display("Testing Hamming(7,4) Decoder with Error Correction...");

        // ===== Correct codewords (no error) =====
        check(7'b0000000, 4'b0000, 1'b0, 1'b0, "correct cw data=0000");
        check(7'b0000111, 4'b0001, 1'b0, 1'b0, "correct cw data=0001");
        check(7'b0011001, 4'b0010, 1'b0, 1'b0, "correct cw data=0010");
        check(7'b0011110, 4'b0011, 1'b0, 1'b0, "correct cw data=0011");
        check(7'b0101010, 4'b0100, 1'b0, 1'b0, "correct cw data=0100");
        check(7'b0101101, 4'b0101, 1'b0, 1'b0, "correct cw data=0101");
        check(7'b0110011, 4'b0110, 1'b0, 1'b0, "correct cw data=0110");
        check(7'b0110100, 4'b0111, 1'b0, 1'b0, "correct cw data=0111");
        check(7'b1001011, 4'b1000, 1'b0, 1'b0, "correct cw data=1000");
        check(7'b1001100, 4'b1001, 1'b0, 1'b0, "correct cw data=1001");
        check(7'b1010010, 4'b1010, 1'b0, 1'b0, "correct cw data=1010");
        check(7'b1010101, 4'b1011, 1'b0, 1'b0, "correct cw data=1011");
        check(7'b1100001, 4'b1100, 1'b0, 1'b0, "correct cw data=1100");
        check(7'b1100110, 4'b1101, 1'b0, 1'b0, "correct cw data=1101");
        check(7'b1111000, 4'b1110, 1'b0, 1'b0, "correct cw data=1110");
        check(7'b1111111, 4'b1111, 1'b0, 1'b0, "correct cw data=1111");

        // ===== Single-bit errors on data=0000 (encoded=0000000) =====
        check(7'b0000001, 4'b0000, 1'b1, 1'b1, "data=0000 err@bit0");
        check(7'b0000010, 4'b0000, 1'b1, 1'b1, "data=0000 err@bit1");
        check(7'b0000100, 4'b0000, 1'b1, 1'b1, "data=0000 err@bit2");
        check(7'b0001000, 4'b0000, 1'b1, 1'b1, "data=0000 err@bit3");
        check(7'b0010000, 4'b0000, 1'b1, 1'b1, "data=0000 err@bit4");
        check(7'b0100000, 4'b0000, 1'b1, 1'b1, "data=0000 err@bit5");
        check(7'b1000000, 4'b0000, 1'b1, 1'b1, "data=0000 err@bit6");

        // ===== Single-bit errors on data=1010 (encoded=1010010) =====
        check(7'b1010011, 4'b1010, 1'b1, 1'b1, "data=1010 err@bit0");
        check(7'b1010000, 4'b1010, 1'b1, 1'b1, "data=1010 err@bit1");
        check(7'b1010110, 4'b1010, 1'b1, 1'b1, "data=1010 err@bit2");
        check(7'b1011010, 4'b1010, 1'b1, 1'b1, "data=1010 err@bit3");
        check(7'b1000010, 4'b1010, 1'b1, 1'b1, "data=1010 err@bit4");
        check(7'b1110010, 4'b1010, 1'b1, 1'b1, "data=1010 err@bit5");
        check(7'b0010010, 4'b1010, 1'b1, 1'b1, "data=1010 err@bit6");

        // ===== Single-bit errors on data=0101 (encoded=0101101) =====
        check(7'b0101100, 4'b0101, 1'b1, 1'b1, "data=0101 err@bit0");
        check(7'b0101111, 4'b0101, 1'b1, 1'b1, "data=0101 err@bit1");
        check(7'b0101001, 4'b0101, 1'b1, 1'b1, "data=0101 err@bit2");
        check(7'b0100101, 4'b0101, 1'b1, 1'b1, "data=0101 err@bit3");
        check(7'b0111101, 4'b0101, 1'b1, 1'b1, "data=0101 err@bit4");
        check(7'b0001101, 4'b0101, 1'b1, 1'b1, "data=0101 err@bit5");
        check(7'b1101101, 4'b0101, 1'b1, 1'b1, "data=0101 err@bit6");

        // ===== Single-bit errors on data=1111 (encoded=1111111) =====
        check(7'b1111110, 4'b1111, 1'b1, 1'b1, "data=1111 err@bit0");
        check(7'b1111101, 4'b1111, 1'b1, 1'b1, "data=1111 err@bit1");
        check(7'b1111011, 4'b1111, 1'b1, 1'b1, "data=1111 err@bit2");
        check(7'b1110111, 4'b1111, 1'b1, 1'b1, "data=1111 err@bit3");
        check(7'b1101111, 4'b1111, 1'b1, 1'b1, "data=1111 err@bit4");
        check(7'b1011111, 4'b1111, 1'b1, 1'b1, "data=1111 err@bit5");
        check(7'b0111111, 4'b1111, 1'b1, 1'b1, "data=1111 err@bit6");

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

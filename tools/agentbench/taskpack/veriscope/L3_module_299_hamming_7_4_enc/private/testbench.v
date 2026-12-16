`timescale 1ns/1ps

module tb_hamming_7_4_enc;

    reg [3:0] data;
    wire [6:0] encoded;

    hamming_7_4_enc uut (
        .data(data),
        .encoded(encoded)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [3:0] t_data;
        input [6:0] exp_encoded;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            data = t_data;
            #10;
            if (encoded === exp_encoded) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - data=%b, encoded=%b, expected=%b",
                         test_num, test_desc, t_data, encoded, exp_encoded);
            end
        end
    endtask

    initial begin
        $display("Testing Hamming(7,4) Encoder...");

        // Test all 16 possible 4-bit inputs
        check(4'b0000, 7'b0000000, "data=0000");
        check(4'b0001, 7'b0000111, "data=0001");
        check(4'b0010, 7'b0011001, "data=0010");
        check(4'b0011, 7'b0011110, "data=0011");
        check(4'b0100, 7'b0101010, "data=0100");
        check(4'b0101, 7'b0101101, "data=0101");
        check(4'b0110, 7'b0110011, "data=0110");
        check(4'b0111, 7'b0110100, "data=0111");
        check(4'b1000, 7'b1001011, "data=1000");
        check(4'b1001, 7'b1001100, "data=1001");
        check(4'b1010, 7'b1010010, "data=1010");
        check(4'b1011, 7'b1010101, "data=1011");
        check(4'b1100, 7'b1100001, "data=1100");
        check(4'b1101, 7'b1100110, "data=1101");
        check(4'b1110, 7'b1111000, "data=1110");
        check(4'b1111, 7'b1111111, "data=1111");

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

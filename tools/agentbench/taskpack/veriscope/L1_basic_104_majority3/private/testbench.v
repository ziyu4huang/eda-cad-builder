`timescale 1ns/1ps

module tb_majority3;
    reg a, b, c;
    wire y;

    // Instantiate the module under test
    majority3 uut (
        .a(a),
        .b(b),
        .c(c),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num;
    reg [2:0] inputs;
    reg expected;

    initial begin
        $display("Testing 3-input majority voter...");

        // Exhaustively test all 8 input combinations using a loop
        for (inputs = 3'b000; inputs < 3'b111; inputs = inputs + 1) begin
            a = inputs[2]; b = inputs[1]; c = inputs[0];
            // Compute expected: majority is 1 when 2 or more inputs are 1
            expected = (inputs[2] & inputs[1]) | (inputs[1] & inputs[0]) | (inputs[2] & inputs[0]);
            test_num = inputs + 1;
            #10;
            if (y === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: majority(%b, %b, %b) = %b", test_num, a, b, c, y);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: majority(%b, %b, %b) = %b (expected %b)", test_num, a, b, c, y, expected);
            end
        end

        // Test the last combination (3'b111) since the loop stops before it
        a = 1; b = 1; c = 1; #10;
        expected = 1'b1;
        test_num = 8;
        if (y === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test %0d: majority(%b, %b, %b) = %b", test_num, a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: majority(%b, %b, %b) = %b (expected %b)", test_num, a, b, c, y, expected);
        end

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);

        if (fail_count == 0) begin
            $display("TEST PASSED");
        end else begin
            $display("TEST FAILED");
        end
        $display("=================================");

        $finish;
    end
endmodule

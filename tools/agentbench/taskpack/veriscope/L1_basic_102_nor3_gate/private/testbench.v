`timescale 1ns/1ps

module tb_nor3_gate;
    reg a, b, c;
    wire y;

    // Instantiate the module under test
    nor3_gate uut (
        .a(a),
        .b(b),
        .c(c),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    task check_result;
        input expected;
        input integer test_num;
        begin
            if (y === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: ~(%b | %b | %b) = %b", test_num, a, b, c, y);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: ~(%b | %b | %b) = %b (expected %b)", test_num, a, b, c, y, expected);
            end
        end
    endtask

    initial begin
        $display("Testing 3-input NOR gate...");

        // Test case 1: a=0, b=0, c=0 -> y=1 (only case where output is 1)
        a = 0; b = 0; c = 0; #10;
        check_result(1'b1, 1);

        // Test case 2: a=0, b=0, c=1 -> y=0
        a = 0; b = 0; c = 1; #10;
        check_result(1'b0, 2);

        // Test case 3: a=0, b=1, c=0 -> y=0
        a = 0; b = 1; c = 0; #10;
        check_result(1'b0, 3);

        // Test case 4: a=0, b=1, c=1 -> y=0
        a = 0; b = 1; c = 1; #10;
        check_result(1'b0, 4);

        // Test case 5: a=1, b=0, c=0 -> y=0
        a = 1; b = 0; c = 0; #10;
        check_result(1'b0, 5);

        // Test case 6: a=1, b=0, c=1 -> y=0
        a = 1; b = 0; c = 1; #10;
        check_result(1'b0, 6);

        // Test case 7: a=1, b=1, c=0 -> y=0
        a = 1; b = 1; c = 0; #10;
        check_result(1'b0, 7);

        // Test case 8: a=1, b=1, c=1 -> y=0
        a = 1; b = 1; c = 1; #10;
        check_result(1'b0, 8);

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

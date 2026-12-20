`timescale 1ns/1ps

module tb_dual_comp_4bit;
    reg [3:0] a, b, c, d;
    wire ab_gt, ab_eq, ab_lt;
    wire cd_gt, cd_eq, cd_lt;

    // Instantiate the module under test
    dual_comp_4bit uut (
        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .ab_gt(ab_gt),
        .ab_eq(ab_eq),
        .ab_lt(ab_lt),
        .cd_gt(cd_gt),
        .cd_eq(cd_eq),
        .cd_lt(cd_lt)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    task check_dual;
        input [3:0] ta, tb, tc, td;
        input exp_ab_gt, exp_ab_eq, exp_ab_lt;
        input exp_cd_gt, exp_cd_eq, exp_cd_lt;
        input integer tnum;
        reg ab_ok, cd_ok;
        begin
            a = ta; b = tb; c = tc; d = td;
            #10;
            ab_ok = (ab_gt === exp_ab_gt) && (ab_eq === exp_ab_eq) && (ab_lt === exp_ab_lt);
            cd_ok = (cd_gt === exp_cd_gt) && (cd_eq === exp_cd_eq) && (cd_lt === exp_cd_lt);
            if (ab_ok && cd_ok) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: a=%0d b=%0d c=%0d d=%0d", tnum, ta, tb, tc, td);
            end else begin
                fail_count = fail_count + 1;
                if (!ab_ok)
                    $display("[FAIL] Test %0d AB: a=%0d b=%0d -> gt=%b eq=%b lt=%b (exp %b %b %b)",
                             tnum, ta, tb, ab_gt, ab_eq, ab_lt, exp_ab_gt, exp_ab_eq, exp_ab_lt);
                if (!cd_ok)
                    $display("[FAIL] Test %0d CD: c=%0d d=%0d -> gt=%b eq=%b lt=%b (exp %b %b %b)",
                             tnum, tc, td, cd_gt, cd_eq, cd_lt, exp_cd_gt, exp_cd_eq, exp_cd_lt);
            end
        end
    endtask

    initial begin
        $display("Testing dual_comp_4bit...");

        //                    a   b   c   d   ab_gt ab_eq ab_lt  cd_gt cd_eq cd_lt  test#
        // Both pairs equal
        check_dual(4'd0,  4'd0,  4'd0,  4'd0,  0,1,0,  0,1,0,  1);
        check_dual(4'd15, 4'd15, 4'd15, 4'd15, 0,1,0,  0,1,0,  2);
        check_dual(4'd7,  4'd7,  4'd8,  4'd8,  0,1,0,  0,1,0,  3);

        // AB greater, CD less
        check_dual(4'd10, 4'd3,  4'd2,  4'd9,  1,0,0,  0,0,1,  4);
        check_dual(4'd15, 4'd0,  4'd0,  4'd15, 1,0,0,  0,0,1,  5);

        // AB less, CD greater
        check_dual(4'd1,  4'd14, 4'd12, 4'd5,  0,0,1,  1,0,0,  6);
        check_dual(4'd0,  4'd1,  4'd1,  4'd0,  0,0,1,  1,0,0,  7);

        // AB greater, CD equal
        check_dual(4'd8,  4'd4,  4'd6,  4'd6,  1,0,0,  0,1,0,  8);

        // AB equal, CD greater
        check_dual(4'd5,  4'd5,  4'd13, 4'd2,  0,1,0,  1,0,0,  9);

        // AB less, CD equal
        check_dual(4'd3,  4'd11, 4'd9,  4'd9,  0,0,1,  0,1,0,  10);

        // AB equal, CD less
        check_dual(4'd4,  4'd4,  4'd3,  4'd7,  0,1,0,  0,0,1,  11);

        // Both pairs greater
        check_dual(4'd9,  4'd2,  4'd14, 4'd1,  1,0,0,  1,0,0,  12);

        // Both pairs less
        check_dual(4'd1,  4'd13, 4'd2,  4'd11, 0,0,1,  0,0,1,  13);

        // Adjacent values
        check_dual(4'd6,  4'd5,  4'd5,  4'd6,  1,0,0,  0,0,1,  14);
        check_dual(4'd5,  4'd6,  4'd6,  4'd5,  0,0,1,  1,0,0,  15);

        // Max vs min
        check_dual(4'd15, 4'd0,  4'd15, 4'd0,  1,0,0,  1,0,0,  16);
        check_dual(4'd0,  4'd15, 4'd0,  4'd15, 0,0,1,  0,0,1,  17);

        // Symmetric patterns
        check_dual(4'd10, 4'd5,  4'd5,  4'd10, 1,0,0,  0,0,1,  18);

        // Near-middle values
        check_dual(4'd7,  4'd8,  4'd8,  4'd7,  0,0,1,  1,0,0,  19);
        check_dual(4'd8,  4'd7,  4'd7,  4'd8,  1,0,0,  0,0,1,  20);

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

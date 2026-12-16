`timescale 1ns/1ps

module tb_quadrature_decoder;

    reg clk, rst, a, b;
    wire [7:0] count;
    wire direction;

    quadrature_decoder uut(.clk(clk), .rst(rst), .a(a), .b(b),
                            .count(count), .direction(direction));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_count;
        input exp_dir;
        input [255:0] msg;
        begin
            if (count === exp_count && direction === exp_dir) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: count=%0d(exp %0d) dir=%b(exp %b)",
                         msg, count, exp_count, direction, exp_dir);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; a = 0; b = 0;
        #20;
        rst = 0;

        #10;
        check(8'd0, 1'b0, "initial: count=0, dir=0 after reset");

        // ====== Test 1: CW rotation (AB: 00->01->11->10->00) ======
        // Step 1: AB = 01
        a = 0; b = 1;
        #10;
        check(8'd1, 1'b0, "CW step1 (00->01): count=1, dir=CW");

        // Step 2: AB = 11
        a = 1; b = 1;
        #10;
        check(8'd2, 1'b0, "CW step2 (01->11): count=2, dir=CW");

        // Step 3: AB = 10
        a = 1; b = 0;
        #10;
        check(8'd3, 1'b0, "CW step3 (11->10): count=3, dir=CW");

        // Step 4: AB = 00
        a = 0; b = 0;
        #10;
        check(8'd4, 1'b0, "CW step4 (10->00): count=4, dir=CW");

        // ====== Test 2: Another CW rotation ======
        a = 0; b = 1;
        #10;
        check(8'd5, 1'b0, "CW2 step1: count=5");

        a = 1; b = 1;
        #10;
        check(8'd6, 1'b0, "CW2 step2: count=6");

        a = 1; b = 0;
        #10;
        check(8'd7, 1'b0, "CW2 step3: count=7");

        a = 0; b = 0;
        #10;
        check(8'd8, 1'b0, "CW2 step4: count=8");

        // ====== Test 3: CCW rotation (AB: 00->10->11->01->00) ======
        // Step 1: AB = 10
        a = 1; b = 0;
        #10;
        check(8'd7, 1'b1, "CCW step1 (00->10): count=7, dir=CCW");

        // Step 2: AB = 11
        a = 1; b = 1;
        #10;
        check(8'd6, 1'b1, "CCW step2 (10->11): count=6, dir=CCW");

        // Step 3: AB = 01
        a = 0; b = 1;
        #10;
        check(8'd5, 1'b1, "CCW step3 (11->01): count=5, dir=CCW");

        // Step 4: AB = 00
        a = 0; b = 0;
        #10;
        check(8'd4, 1'b1, "CCW step4 (01->00): count=4, dir=CCW");

        // ====== Test 4: More CCW to go below initial ======
        a = 1; b = 0;
        #10;
        check(8'd3, 1'b1, "CCW more step1: count=3");

        a = 1; b = 1;
        #10;
        check(8'd2, 1'b1, "CCW more step2: count=2");

        a = 0; b = 1;
        #10;
        check(8'd1, 1'b1, "CCW more step3: count=1");

        a = 0; b = 0;
        #10;
        check(8'd0, 1'b1, "CCW more step4: count=0");

        // ====== Test 5: No change (AB stays 00) ======
        #10;
        check(8'd0, 1'b1, "no change: count stays 0, dir stays CCW");

        #10;
        check(8'd0, 1'b1, "no change: still 0");

        // ====== Test 6: Direction change (CW after CCW) ======
        a = 0; b = 1;
        #10;
        check(8'd1, 1'b0, "direction change: CW after CCW, count=1, dir=CW");

        // ====== Test 7: Reset mid-operation ======
        rst = 1;
        #10;
        check(8'd0, 1'b0, "reset: count=0, dir=0");
        rst = 0;
        a = 0; b = 0;

        #10;
        check(8'd0, 1'b0, "after reset: count=0, dir=0");

        #10;

        // Summary
        $display("-----------------------------");
        $display("Pass: %0d, Fail: %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule

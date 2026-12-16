`timescale 1ns/1ps

module tb_mag_comp_16;

    reg  [15:0] a, b;
    wire        gt, eq, lt;

    mag_comp_16 uut (
        .a(a),
        .b(b),
        .gt(gt),
        .eq(eq),
        .lt(lt)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [15:0] t_a, t_b;
        input        exp_gt, exp_eq, exp_lt;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            a = t_a;
            b = t_b;
            #10;
            if (gt === exp_gt && eq === exp_eq && lt === exp_lt) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - a=%h b=%h gt=%b(exp %b) eq=%b(exp %b) lt=%b(exp %b)",
                         test_num, test_desc, t_a, t_b, gt, exp_gt, eq, exp_eq, lt, exp_lt);
            end
        end
    endtask

    initial begin
        $display("Testing 16-Bit Magnitude Comparator...");

        // Equal cases
        check(16'h0000, 16'h0000, 1'b0, 1'b1, 1'b0, "0==0");
        check(16'hFFFF, 16'hFFFF, 1'b0, 1'b1, 1'b0, "FFFF==FFFF");
        check(16'h1234, 16'h1234, 1'b0, 1'b1, 1'b0, "1234==1234");
        check(16'h8000, 16'h8000, 1'b0, 1'b1, 1'b0, "8000==8000");
        check(16'hAAAA, 16'hAAAA, 1'b0, 1'b1, 1'b0, "AAAA==AAAA");
        check(16'h5555, 16'h5555, 1'b0, 1'b1, 1'b0, "5555==5555");

        // Greater than cases
        check(16'h0001, 16'h0000, 1'b1, 1'b0, 1'b0, "1>0");
        check(16'hFFFF, 16'h0000, 1'b1, 1'b0, 1'b0, "FFFF>0");
        check(16'hFFFF, 16'hFFFE, 1'b1, 1'b0, 1'b0, "FFFF>FFFE");
        check(16'h8000, 16'h7FFF, 1'b1, 1'b0, 1'b0, "8000>7FFF");
        check(16'h0100, 16'h00FF, 1'b1, 1'b0, 1'b0, "0100>00FF");
        check(16'hABCD, 16'hABCC, 1'b1, 1'b0, 1'b0, "ABCD>ABCC");
        check(16'h1000, 16'h0FFF, 1'b1, 1'b0, 1'b0, "1000>0FFF");
        check(16'hF000, 16'h0FFF, 1'b1, 1'b0, 1'b0, "F000>0FFF");

        // Less than cases
        check(16'h0000, 16'h0001, 1'b0, 1'b0, 1'b1, "0<1");
        check(16'h0000, 16'hFFFF, 1'b0, 1'b0, 1'b1, "0<FFFF");
        check(16'hFFFE, 16'hFFFF, 1'b0, 1'b0, 1'b1, "FFFE<FFFF");
        check(16'h7FFF, 16'h8000, 1'b0, 1'b0, 1'b1, "7FFF<8000");
        check(16'h00FF, 16'h0100, 1'b0, 1'b0, 1'b1, "00FF<0100");
        check(16'hABCC, 16'hABCD, 1'b0, 1'b0, 1'b1, "ABCC<ABCD");
        check(16'h0FFF, 16'h1000, 1'b0, 1'b0, 1'b1, "0FFF<1000");

        // MSB difference decides
        check(16'h8000, 16'h0001, 1'b1, 1'b0, 1'b0, "MSB diff: 8000>0001");
        check(16'h0001, 16'h8000, 1'b0, 1'b0, 1'b1, "MSB diff: 0001<8000");

        // Differ in middle bits
        check(16'hFF0F, 16'hFF00, 1'b1, 1'b0, 1'b0, "mid diff: FF0F>FF00");
        check(16'hFF00, 16'hFF0F, 1'b0, 1'b0, 1'b1, "mid diff: FF00<FF0F");

        // Differ only in LSB
        check(16'hFFFE, 16'hFFFF, 1'b0, 1'b0, 1'b1, "LSB diff: FFFE<FFFF");
        check(16'hFFFF, 16'hFFFE, 1'b1, 1'b0, 1'b0, "LSB diff: FFFF>FFFE");

        // Alternating patterns
        check(16'hAAAA, 16'h5555, 1'b1, 1'b0, 1'b0, "AAAA>5555");
        check(16'h5555, 16'hAAAA, 1'b0, 1'b0, 1'b1, "5555<AAAA");

        // Sequential values
        check(16'h0100, 16'h0101, 1'b0, 1'b0, 1'b1, "0100<0101");
        check(16'h0101, 16'h0100, 1'b1, 1'b0, 1'b0, "0101>0100");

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

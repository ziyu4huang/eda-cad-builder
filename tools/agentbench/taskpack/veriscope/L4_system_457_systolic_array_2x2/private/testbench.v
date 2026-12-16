`timescale 1ns/1ps

module tb_systolic_2x2;

    reg clk, rst, start;
    reg [7:0] a00, a01, a10, a11;
    reg [7:0] b00, b01, b10, b11;
    wire [19:0] c00, c01, c10, c11;
    wire done;

    systolic_2x2 uut (
        .clk(clk), .rst(rst), .start(start),
        .a00(a00), .a01(a01), .a10(a10), .a11(a11),
        .b00(b00), .b01(b01), .b10(b10), .b11(b11),
        .c00(c00), .c01(c01), .c10(c10), .c11(c11),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task wait_done;
        integer timeout;
        begin
            timeout = 0;
            while (!done && timeout < 100) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
        end
    endtask

    task check_result;
        input [19:0] exp00, exp01, exp10, exp11;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (c00 === exp00 && c01 === exp01 && c10 === exp10 && c11 === exp11) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  c00=%0d(exp %0d) c01=%0d(exp %0d) c10=%0d(exp %0d) c11=%0d(exp %0d)",
                    c00, exp00, c01, exp01, c10, exp10, c11, exp11);
            end
        end
    endtask

    initial begin
        $display("Testing 2x2 Systolic Array...");

        rst = 1; start = 0;
        a00 = 0; a01 = 0; a10 = 0; a11 = 0;
        b00 = 0; b01 = 0; b10 = 0; b11 = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: Reset state
        test_num = test_num + 1;
        if (done === 1'b0 && c00 === 20'd0 && c01 === 20'd0 && c10 === 20'd0 && c11 === 20'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state", test_num);
        end

        rst = 0;
        @(posedge clk); #1;

        // Test 2: Identity matrix * identity matrix
        // A = I, B = I -> C = I
        // A = |1 0| B = |1 0| C = |1 0|
        //     |0 1|     |0 1|     |0 1|
        a00 = 8'd1; a01 = 8'd0; a10 = 8'd0; a11 = 8'd1;
        b00 = 8'd1; b01 = 8'd0; b10 = 8'd0; b11 = 8'd1;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_done;
        check_result(20'd1, 20'd0, 20'd0, 20'd1, "Identity * Identity");
        @(posedge clk); #1;

        // Test 3: done deasserts after 1 cycle
        test_num = test_num + 1;
        if (done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: done should deassert after 1 cycle", test_num);
        end

        // Test 4: Simple multiplication
        // A = |2 3| B = |1 2| C = |2+12 4+9|  = |14 13|
        //     |4 5|     |4 3|     |4+20 8+15|   |24 23|
        a00 = 8'd2; a01 = 8'd3; a10 = 8'd4; a11 = 8'd5;
        b00 = 8'd1; b01 = 8'd2; b10 = 8'd4; b11 = 8'd3;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_done;
        check_result(20'd14, 20'd13, 20'd24, 20'd23, "Simple multiply");
        @(posedge clk); #1;

        // Test 5: All zeros
        a00 = 8'd0; a01 = 8'd0; a10 = 8'd0; a11 = 8'd0;
        b00 = 8'd5; b01 = 8'd6; b10 = 8'd7; b11 = 8'd8;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_done;
        check_result(20'd0, 20'd0, 20'd0, 20'd0, "Zero matrix * B");
        @(posedge clk); #1;

        // Test 6: Scalar multiplication (A = k*I)
        // A = |10 0| B = |3 7| C = |30 70|
        //     |0 10|     |2 5|     |20 50|
        a00 = 8'd10; a01 = 8'd0; a10 = 8'd0; a11 = 8'd10;
        b00 = 8'd3;  b01 = 8'd7; b10 = 8'd2; b11 = 8'd5;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_done;
        check_result(20'd30, 20'd70, 20'd20, 20'd50, "Scalar multiply");
        @(posedge clk); #1;

        // Test 7: Large values (near 255)
        // A = |255  1| B = |255  1| C = |255*255+1*1   255*1+1*255  | = |65026 510|
        //     |  1 255|     |  1 255|     |1*255+255*1   1*1+255*255  |   |510  65026|
        a00 = 8'd255; a01 = 8'd1; a10 = 8'd1; a11 = 8'd255;
        b00 = 8'd255; b01 = 8'd1; b10 = 8'd1; b11 = 8'd255;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_done;
        check_result(20'd65026, 20'd510, 20'd510, 20'd65026, "Large values");
        @(posedge clk); #1;

        // Test 8: All ones
        // A = |1 1| B = |1 1| C = |2 2|
        //     |1 1|     |1 1|     |2 2|
        a00 = 8'd1; a01 = 8'd1; a10 = 8'd1; a11 = 8'd1;
        b00 = 8'd1; b01 = 8'd1; b10 = 8'd1; b11 = 8'd1;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_done;
        check_result(20'd2, 20'd2, 20'd2, 20'd2, "All ones");
        @(posedge clk); #1;

        // Test 9: Max values
        // A = |255 255| B = |255 255| C = |255*255+255*255  same| = |130050 130050|
        //     |255 255|     |255 255|     |same               same|   |130050 130050|
        a00 = 8'd255; a01 = 8'd255; a10 = 8'd255; a11 = 8'd255;
        b00 = 8'd255; b01 = 8'd255; b10 = 8'd255; b11 = 8'd255;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_done;
        check_result(20'd130050, 20'd130050, 20'd130050, 20'd130050, "Max values");
        @(posedge clk); #1;

        // Test 10: Outputs hold until next done
        test_num = test_num + 1;
        if (c00 === 20'd130050) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Output should hold value", test_num);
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
        #200000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

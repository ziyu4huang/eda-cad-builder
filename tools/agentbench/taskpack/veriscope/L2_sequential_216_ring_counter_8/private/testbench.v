`timescale 1ns/1ps

module tb_ring_counter_8;

    reg clk, rst;
    wire [7:0] q;

    ring_counter_8 uut(.clk(clk), .rst(rst), .q(q));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] expected;
        input [255:0] msg;
        begin
            if (q === expected) begin
                $display("[PASS] %0s: q=%b", msg, q);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: q=%b, expected %b", msg, q, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // Expected walking-1 pattern
    reg [7:0] expected_seq [0:7];

    initial begin
        expected_seq[0] = 8'b00000001;
        expected_seq[1] = 8'b00000010;
        expected_seq[2] = 8'b00000100;
        expected_seq[3] = 8'b00001000;
        expected_seq[4] = 8'b00010000;
        expected_seq[5] = 8'b00100000;
        expected_seq[6] = 8'b01000000;
        expected_seq[7] = 8'b10000000;
    end

    integer i;

    initial begin
        // ====== Reset ======
        rst = 1;
        @(posedge clk); #1;
        check(8'b00000001, "q after reset");

        // Hold reset for another cycle
        @(posedge clk); #1;
        check(8'b00000001, "q held during reset");

        // ====== Release reset, verify full 8-cycle walking-1 ======
        rst = 0;

        // First cycle after reset release: q should shift from 00000001 to 00000010
        for (i = 1; i < 8; i = i + 1) begin
            @(posedge clk); #1;
            check(expected_seq[i], "walking-1 cycle");
        end

        // ====== Verify wrap-around: should return to 00000001 ======
        @(posedge clk); #1;
        check(8'b00000001, "wrap-around back to 00000001");

        // ====== Verify second full cycle ======
        for (i = 1; i < 8; i = i + 1) begin
            @(posedge clk); #1;
            check(expected_seq[i], "2nd cycle walking-1");
        end

        // Verify second wrap-around
        @(posedge clk); #1;
        check(8'b00000001, "2nd wrap-around back to 00000001");

        // ====== Mid-operation reset ======
        // Advance a few steps
        @(posedge clk); #1;  // -> 00000010
        @(posedge clk); #1;  // -> 00000100
        @(posedge clk); #1;  // -> 00001000
        check(8'b00001000, "q=00001000 before mid-operation reset");

        rst = 1;
        @(posedge clk); #1;
        check(8'b00000001, "q reset to 00000001 after mid-op reset");

        rst = 0;
        @(posedge clk); #1;
        check(8'b00000010, "q resumes to 00000010 after reset release");

        @(posedge clk); #1;
        check(8'b00000100, "q continues to 00000100");

        #20;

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

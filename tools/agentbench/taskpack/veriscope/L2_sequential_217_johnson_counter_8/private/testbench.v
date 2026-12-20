`timescale 1ns/1ps

module tb_johnson_counter_8;

    reg clk, rst;
    wire [7:0] q;

    johnson_counter_8 uut(.clk(clk), .rst(rst), .q(q));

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

    // Full 16-state Johnson sequence
    reg [7:0] johnson_seq [0:15];

    initial begin
        johnson_seq[0]  = 8'b00000000;
        johnson_seq[1]  = 8'b10000000;
        johnson_seq[2]  = 8'b11000000;
        johnson_seq[3]  = 8'b11100000;
        johnson_seq[4]  = 8'b11110000;
        johnson_seq[5]  = 8'b11111000;
        johnson_seq[6]  = 8'b11111100;
        johnson_seq[7]  = 8'b11111110;
        johnson_seq[8]  = 8'b11111111;
        johnson_seq[9]  = 8'b01111111;
        johnson_seq[10] = 8'b00111111;
        johnson_seq[11] = 8'b00011111;
        johnson_seq[12] = 8'b00001111;
        johnson_seq[13] = 8'b00000111;
        johnson_seq[14] = 8'b00000011;
        johnson_seq[15] = 8'b00000001;
    end

    integer i;

    initial begin
        // ====== Reset ======
        rst = 1;
        @(posedge clk); #1;
        check(8'b00000000, "q=0 after reset");

        // Hold reset another cycle
        @(posedge clk); #1;
        check(8'b00000000, "q=0 held during reset");

        // ====== Release reset, verify full 16-state Johnson sequence ======
        rst = 0;

        for (i = 1; i <= 15; i = i + 1) begin
            @(posedge clk); #1;
            check(johnson_seq[i], "Johnson state");
        end

        // ====== Verify wrap-around back to 00000000 ======
        @(posedge clk); #1;
        check(8'b00000000, "wrap-around back to 00000000");

        // ====== Verify a few more states of second cycle ======
        @(posedge clk); #1;
        check(8'b10000000, "2nd cycle state 1");

        @(posedge clk); #1;
        check(8'b11000000, "2nd cycle state 2");

        // ====== Mid-operation reset ======
        // Advance a few more
        @(posedge clk); #1;  // 11100000
        @(posedge clk); #1;  // 11110000
        check(8'b11110000, "q=11110000 before mid-op reset");

        rst = 1;
        @(posedge clk); #1;
        check(8'b00000000, "q=0 after mid-operation reset");

        rst = 0;
        @(posedge clk); #1;
        check(8'b10000000, "q resumes to 10000000 after reset release");

        @(posedge clk); #1;
        check(8'b11000000, "q continues to 11000000");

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

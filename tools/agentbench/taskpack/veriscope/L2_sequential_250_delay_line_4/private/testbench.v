`timescale 1ns/1ps

module tb_delay_line_4;

    reg clk, rst;
    reg [7:0] data_in;
    wire [7:0] data_out;

    delay_line_4 uut(.clk(clk), .rst(rst), .data_in(data_in), .data_out(data_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_val;
        input [255:0] msg;
        begin
            if (data_out === exp_val) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: data_out=%0d (exp %0d)", msg, data_out, exp_val);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; data_in = 8'd0;
        #20;
        rst = 0;
        #10;
        check(8'd0, "after reset: data_out=0");

        // ====== Test 1: Push value 10, expect 4-cycle delay ======
        data_in = 8'd10;
        #10; // cycle 1: stage[0]=10
        check(8'd0, "cycle 1 after push 10: data_out=0");

        data_in = 8'd20;
        #10; // cycle 2: stage[0]=20, stage[1]=10
        check(8'd0, "cycle 2 after push 20: data_out=0");

        data_in = 8'd30;
        #10; // cycle 3: stage[0]=30, stage[1]=20, stage[2]=10
        check(8'd0, "cycle 3 after push 30: data_out=0");

        data_in = 8'd40;
        #10; // cycle 4: stage[0]=40, stage[1]=30, stage[2]=20, stage[3]=10
        check(8'd10, "cycle 4 after push 40: data_out=10 (delayed 4 cycles)");

        // ====== Test 2: Continue pushing, verify pipeline ======
        data_in = 8'd50;
        #10;
        check(8'd20, "cycle 5: data_out=20");

        data_in = 8'd60;
        #10;
        check(8'd30, "cycle 6: data_out=30");

        data_in = 8'd70;
        #10;
        check(8'd40, "cycle 7: data_out=40");

        data_in = 8'd80;
        #10;
        check(8'd50, "cycle 8: data_out=50");

        data_in = 8'd90;
        #10;
        check(8'd60, "cycle 9: data_out=60");

        // ====== Test 3: Hold input constant ======
        data_in = 8'd100;
        #10;
        check(8'd70, "cycle 10: data_out=70");

        #10;
        check(8'd80, "cycle 11: data_out=80 (input=100 held)");

        #10;
        check(8'd90, "cycle 12: data_out=90");

        #10;
        check(8'd100, "cycle 13: data_out=100");

        #10;
        check(8'd100, "cycle 14: data_out=100 (all stages filled with 100)");

        // ====== Test 4: Change input and verify ======
        data_in = 8'd255;
        #10;
        check(8'd100, "push 255: data_out=100 (3 cycles of 100 remain)");

        data_in = 8'd0;
        #10;
        check(8'd100, "push 0: data_out=100");

        data_in = 8'd128;
        #10;
        check(8'd100, "push 128: data_out=100");

        data_in = 8'd1;
        #10;
        check(8'd255, "push 1: data_out=255 (255 exits pipeline)");

        #10;
        check(8'd0, "data_out=0 exits");

        #10;
        check(8'd128, "data_out=128 exits");

        #10;
        check(8'd1, "data_out=1 exits");

        // ====== Test 5: Reset mid-operation ======
        data_in = 8'd42;
        #10;
        // Pipeline has: stage[0]=42, others from previous
        rst = 1;
        #10;
        rst = 0;
        check(8'd0, "reset mid-operation: data_out=0");

        // After reset, need 4 more cycles to see new data
        data_in = 8'd77;
        #10;
        check(8'd0, "after reset cycle 1: data_out=0");

        #10;
        check(8'd0, "after reset cycle 2: data_out=0");

        #10;
        check(8'd0, "after reset cycle 3: data_out=0");

        #10;
        check(8'd77, "after reset cycle 4: data_out=77 (delayed)");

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

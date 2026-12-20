`timescale 1ns/1ps

module tb_valid_ready_latch;

    reg clk, rst;
    reg [7:0] data_in;
    reg valid_in, ack;
    wire [7:0] data_out;
    wire valid_out, ready;

    valid_ready_latch uut(.clk(clk), .rst(rst), .data_in(data_in),
                          .valid_in(valid_in), .ack(ack),
                          .data_out(data_out), .valid_out(valid_out), .ready(ready));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_data;
        input exp_valid_out;
        input exp_ready;
        input [255:0] msg;
        begin
            if (data_out === exp_data && valid_out === exp_valid_out && ready === exp_ready) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: data_out=%0d(exp %0d) valid_out=%b(exp %b) ready=%b(exp %b)",
                         msg, data_out, exp_data, valid_out, exp_valid_out, ready, exp_ready);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Test 1: Reset ======
        rst = 1; valid_in = 0; ack = 0; data_in = 8'd0;
        #20;
        rst = 0;
        #10;
        check(8'd0, 1'b0, 1'b1, "After reset: data=0, valid_out=0, ready=1");

        // ====== Test 2: Push data when ready ======
        valid_in = 1; data_in = 8'd42;
        #10;
        check(8'd42, 1'b1, 1'b0, "Captured data_in=42: valid_out=1, ready=0");
        valid_in = 0;

        // ====== Test 3: Verify data holds ======
        #10;
        check(8'd42, 1'b1, 1'b0, "Data holds at 42 without ack");

        // ====== Test 4: valid_in ignored when not ready ======
        valid_in = 1; data_in = 8'd99;
        #10;
        check(8'd42, 1'b1, 1'b0, "valid_in=1 ignored when ready=0, data still 42");
        valid_in = 0;

        // ====== Test 5: Acknowledge releases data ======
        ack = 1;
        #10;
        ack = 0;
        check(8'd42, 1'b0, 1'b1, "After ack: valid_out=0, ready=1 (data_out holds)");

        // ====== Test 6: ack ignored when valid_out=0 ======
        ack = 1;
        #10;
        ack = 0;
        check(8'd42, 1'b0, 1'b1, "ack ignored when valid_out=0, ready still 1");

        // ====== Test 7: Push second data value ======
        valid_in = 1; data_in = 8'd200;
        #10;
        valid_in = 0;
        check(8'd200, 1'b1, 1'b0, "Captured second data=200");

        // ====== Test 8: Acknowledge second data ======
        ack = 1;
        #10;
        ack = 0;
        check(8'd200, 1'b0, 1'b1, "After ack on second data: released");

        // ====== Test 9: Push and immediately ack next cycle ======
        valid_in = 1; data_in = 8'd77;
        #10;
        valid_in = 0;
        check(8'd77, 1'b1, 1'b0, "Captured data=77");

        ack = 1;
        #10;
        ack = 0;
        check(8'd77, 1'b0, 1'b1, "Immediately acked data=77");

        // ====== Test 10: Push data=0 ======
        valid_in = 1; data_in = 8'd0;
        #10;
        valid_in = 0;
        check(8'd0, 1'b1, 1'b0, "Captured data=0 (zero value)");

        ack = 1;
        #10;
        ack = 0;
        check(8'd0, 1'b0, 1'b1, "Acked data=0");

        // ====== Test 11: Push data=255 (max) ======
        valid_in = 1; data_in = 8'd255;
        #10;
        valid_in = 0;
        check(8'd255, 1'b1, 1'b0, "Captured data=255 (max value)");

        // ====== Test 12: Reset while holding data ======
        rst = 1;
        #10;
        rst = 0;
        check(8'd0, 1'b0, 1'b1, "Reset while holding data: cleared");

        // ====== Test 13: Multiple back-to-back pushes ======
        valid_in = 1; data_in = 8'd10;
        #10;
        valid_in = 0;
        check(8'd10, 1'b1, 1'b0, "Push data=10");

        ack = 1;
        #10;
        ack = 0;
        check(8'd10, 1'b0, 1'b1, "Ack data=10");

        valid_in = 1; data_in = 8'd20;
        #10;
        valid_in = 0;
        check(8'd20, 1'b1, 1'b0, "Push data=20");

        ack = 1;
        #10;
        ack = 0;
        check(8'd20, 1'b0, 1'b1, "Ack data=20");

        valid_in = 1; data_in = 8'd30;
        #10;
        valid_in = 0;
        check(8'd30, 1'b1, 1'b0, "Push data=30");

        ack = 1;
        #10;
        ack = 0;
        check(8'd30, 1'b0, 1'b1, "Ack data=30");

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

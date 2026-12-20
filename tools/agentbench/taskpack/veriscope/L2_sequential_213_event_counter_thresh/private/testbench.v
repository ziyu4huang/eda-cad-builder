`timescale 1ns/1ps

module tb_event_counter_thresh;

    reg clk, rst, event_in;
    reg [7:0] threshold;
    wire [7:0] count;
    wire exceeded;

    event_counter_thresh uut(.clk(clk), .rst(rst), .event_in(event_in),
                              .threshold(threshold), .count(count), .exceeded(exceeded));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    initial begin
        // Reset
        rst = 1; event_in = 0; threshold = 8'd5;
        #20;
        rst = 0;

        // After reset, count=0, exceeded=0 (threshold=5)
        #10;
        if (count === 8'd0 && exceeded === 1'b0) begin
            $display("[PASS] count=0, exceeded=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: count=%0d, exceeded=%b, expected 0/0", count, exceeded);
            fail_count = fail_count + 1;
        end

        // Pulse event 1: count should become 1
        event_in = 1;
        #10;
        event_in = 0;
        if (count === 8'd1 && exceeded === 1'b0) begin
            $display("[PASS] count=1, exceeded=0 after 1 event");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, exceeded=%b, expected 1/0", count, exceeded);
            fail_count = fail_count + 1;
        end

        // Pulse event 2: count should become 2
        event_in = 1;
        #10;
        event_in = 0;
        if (count === 8'd2 && exceeded === 1'b0) begin
            $display("[PASS] count=2, exceeded=0 after 2 events");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, exceeded=%b, expected 2/0", count, exceeded);
            fail_count = fail_count + 1;
        end

        // Hold event_in=0 for a cycle, count should stay 2
        #10;
        if (count === 8'd2) begin
            $display("[PASS] count=2 holds when event_in=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, expected 2 (event_in=0)", count);
            fail_count = fail_count + 1;
        end

        // Pulse events 3 and 4 (hold event_in high for 2 cycles)
        event_in = 1;
        #10; // count=3
        #10; // count=4
        event_in = 0;
        if (count === 8'd4 && exceeded === 1'b0) begin
            $display("[PASS] count=4, exceeded=0 after 4 events");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, exceeded=%b, expected 4/0", count, exceeded);
            fail_count = fail_count + 1;
        end

        // Pulse event 5: count=5, exceeded should go high (5 >= 5)
        event_in = 1;
        #10;
        event_in = 0;
        if (count === 8'd5 && exceeded === 1'b1) begin
            $display("[PASS] count=5, exceeded=1 (threshold reached)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, exceeded=%b, expected 5/1", count, exceeded);
            fail_count = fail_count + 1;
        end

        // Pulse event 6: count=6, exceeded stays high
        event_in = 1;
        #10;
        event_in = 0;
        if (count === 8'd6 && exceeded === 1'b1) begin
            $display("[PASS] count=6, exceeded=1 (above threshold)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, exceeded=%b, expected 6/1", count, exceeded);
            fail_count = fail_count + 1;
        end

        // Change threshold to 10, exceeded should go back to 0
        threshold = 8'd10;
        #1;
        if (exceeded === 1'b0) begin
            $display("[PASS] exceeded=0 after threshold raised to 10 (count=6)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] exceeded=%b, expected 0 (count=%0d, threshold=10)", exceeded, count);
            fail_count = fail_count + 1;
        end

        // Continue counting to 10 (need 4 more events)
        event_in = 1;
        #10; // 7
        #10; // 8
        #10; // 9
        #10; // 10
        event_in = 0;
        if (count === 8'd10 && exceeded === 1'b1) begin
            $display("[PASS] count=10, exceeded=1 (threshold=10 reached)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, exceeded=%b, expected 10/1", count, exceeded);
            fail_count = fail_count + 1;
        end

        // Test reset clears count
        rst = 1;
        #10;
        rst = 0;
        if (count === 8'd0 && exceeded === 1'b0) begin
            $display("[PASS] count=0, exceeded=0 after reset (threshold=10)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: count=%0d, exceeded=%b, expected 0/0", count, exceeded);
            fail_count = fail_count + 1;
        end

        // Test threshold=0: exceeded should be 1 even at count=0
        threshold = 8'd0;
        #1;
        if (exceeded === 1'b1) begin
            $display("[PASS] exceeded=1 with threshold=0 and count=0 (0>=0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] exceeded=%b, expected 1 (threshold=0, count=0)", exceeded);
            fail_count = fail_count + 1;
        end

        // Test threshold=1
        threshold = 8'd1;
        #1;
        if (exceeded === 1'b0) begin
            $display("[PASS] exceeded=0 with threshold=1 and count=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] exceeded=%b, expected 0 (threshold=1, count=0)", exceeded);
            fail_count = fail_count + 1;
        end

        // One event should trigger exceeded
        event_in = 1;
        #10;
        event_in = 0;
        if (count === 8'd1 && exceeded === 1'b1) begin
            $display("[PASS] count=1, exceeded=1 with threshold=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, exceeded=%b, expected 1/1", count, exceeded);
            fail_count = fail_count + 1;
        end

        // Test saturation at 255
        rst = 1;
        #10;
        rst = 0;
        threshold = 8'd255;
        // Rapidly count up to 254
        event_in = 1;
        repeat (254) #10;
        // count should be 254
        if (count === 8'd254 && exceeded === 1'b0) begin
            $display("[PASS] count=254, exceeded=0 (threshold=255)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, exceeded=%b, expected 254/0", count, exceeded);
            fail_count = fail_count + 1;
        end

        // One more event: count=255, exceeded=1
        #10;
        if (count === 8'd255 && exceeded === 1'b1) begin
            $display("[PASS] count=255, exceeded=1 (saturated, threshold=255)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, exceeded=%b, expected 255/1", count, exceeded);
            fail_count = fail_count + 1;
        end

        // One more event: count should stay 255 (saturate)
        #10;
        if (count === 8'd255) begin
            $display("[PASS] count=255 saturated (does not wrap)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] count=%0d, expected 255 (saturation)", count);
            fail_count = fail_count + 1;
        end

        event_in = 0;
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

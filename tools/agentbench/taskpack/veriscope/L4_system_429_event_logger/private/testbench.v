`timescale 1ns/1ps

module tb_event_logger;

    reg clk, rst;
    reg [7:0] event_in;
    reg event_valid;
    reg read_en;
    wire [7:0] log_data;
    wire [15:0] log_timestamp;
    wire log_valid;
    wire [3:0] log_count;
    wire overflow;

    event_logger uut (
        .clk(clk), .rst(rst),
        .event_in(event_in), .event_valid(event_valid),
        .read_en(read_en),
        .log_data(log_data), .log_timestamp(log_timestamp),
        .log_valid(log_valid), .log_count(log_count),
        .overflow(overflow)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Track expected timestamp: increments each clk after reset release
    integer cycle_count;

    task check_val;
        input [255:0] desc;
        input [15:0] got;
        input [15:0] expected;
        begin
            test_num = test_num + 1;
            if (got !== expected) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %0d (exp %0d)", test_num, desc, got, expected);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_read;
        input [7:0] exp_data;
        input [15:0] exp_ts;
        input exp_valid;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (log_data !== exp_data || log_timestamp !== exp_ts || log_valid !== exp_valid) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - data=%h(exp %h) ts=%0d(exp %0d) valid=%b(exp %b)",
                         test_num, desc, log_data, exp_data, log_timestamp, exp_ts, log_valid, exp_valid);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing Event Logger...");

        rst = 1; event_in = 0; event_valid = 0; read_en = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        cycle_count = 0;
        @(posedge clk); #1;
        // After this posedge: timestamp becomes 1 (incremented from 0)
        // But events written HERE would capture timestamp=0 (the value before increment)
        // Actually with non-blocking: timestamp <= timestamp + 1 happens simultaneously
        // So at the posedge where event_valid is seen, the event captures the OLD timestamp
        // No - with NBA, timestamp <= timestamp + 1 and buf_ts[wr_ptr] <= timestamp
        // both read the old value of timestamp. So the stored timestamp is the pre-increment value.
        cycle_count = 1;

        // Test 1: Check initial state
        check_val("Init: log_count", {12'd0, log_count}, 16'd0);
        check_val("Init: overflow", {15'd0, overflow}, 16'd0);
        check_val("Init: log_valid", {15'd0, log_valid}, 16'd0);

        // Test 4: Write first event at cycle_count=1 (timestamp should be 0 due to NBA)
        // Wait - let me re-count. Reset was released, then one posedge passed.
        // At that posedge: timestamp was 0, incremented to 1 (NBA).
        // If we write event_valid=1 NOW, it will be captured at the NEXT posedge.
        // At the next posedge: timestamp reads as 1 (current value before NBA update to 2).

        // Write event A at this point. Next posedge captures it with timestamp=1.
        event_in = 8'hA1;
        event_valid = 1;
        @(posedge clk); #1;
        // Event written with timestamp value = 1 (at this posedge, old ts=1, NBA ts<=2)
        event_valid = 0;
        cycle_count = 2;

        check_val("After write 1: count", {12'd0, log_count}, 16'd1);
        check_val("After write 1: overflow", {15'd0, overflow}, 16'd0);

        // Write second event
        event_in = 8'hB2;
        event_valid = 1;
        @(posedge clk); #1;
        event_valid = 0;
        cycle_count = 3;
        // Timestamp captured = 2

        check_val("After write 2: count", {12'd0, log_count}, 16'd2);

        // Write third event
        event_in = 8'hC3;
        event_valid = 1;
        @(posedge clk); #1;
        event_valid = 0;
        cycle_count = 4;
        // Timestamp captured = 3

        check_val("After write 3: count", {12'd0, log_count}, 16'd3);

        // Read first event: should be A1 with timestamp=1
        read_en = 1;
        @(posedge clk); #1;
        read_en = 0;
        check_read(8'hA1, 16'd1, 1'b1, "Read 1: A1 ts=1");
        check_val("After read 1: count", {12'd0, log_count}, 16'd2);

        // Read second event: B2 with timestamp=2
        read_en = 1;
        @(posedge clk); #1;
        read_en = 0;
        check_read(8'hB2, 16'd2, 1'b1, "Read 2: B2 ts=2");

        // Read third event: C3 with timestamp=3
        read_en = 1;
        @(posedge clk); #1;
        read_en = 0;
        check_read(8'hC3, 16'd3, 1'b1, "Read 3: C3 ts=3");
        check_val("After read 3: count", {12'd0, log_count}, 16'd0);

        // Read from empty buffer
        read_en = 1;
        @(posedge clk); #1;
        read_en = 0;
        check_val("Read empty: valid", {15'd0, log_valid}, 16'd0);

        // Fill buffer to overflow (write 9 events to 8-entry buffer)
        // Record current timestamp
        // We need to track timestamps carefully
        // Let's just write 9 events, one per cycle
        event_valid = 1;
        event_in = 8'h01;
        @(posedge clk); #1; // ts captured at this edge
        event_in = 8'h02;
        @(posedge clk); #1;
        event_in = 8'h03;
        @(posedge clk); #1;
        event_in = 8'h04;
        @(posedge clk); #1;
        event_in = 8'h05;
        @(posedge clk); #1;
        event_in = 8'h06;
        @(posedge clk); #1;
        event_in = 8'h07;
        @(posedge clk); #1;
        event_in = 8'h08;
        @(posedge clk); #1;
        // Buffer now has 8 entries, count=8

        check_val("Full: count", {12'd0, log_count}, 16'd8);
        check_val("Full: no overflow yet", {15'd0, overflow}, 16'd0);

        // Write 9th event (overflow)
        event_in = 8'h09;
        @(posedge clk); #1;
        event_valid = 0;

        check_val("Overflow: count", {12'd0, log_count}, 16'd8);
        check_val("Overflow: flag", {15'd0, overflow}, 16'd1);

        // Read - oldest should be 0x02 (0x01 was overwritten by 0x09)
        read_en = 1;
        @(posedge clk); #1;
        read_en = 0;
        // The oldest entry is 0x02 since 0x01 was overwritten
        test_num = test_num + 1;
        if (log_data !== 8'h02 || log_valid !== 1'b1) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Overflow read - data=%h (exp 02) valid=%b (exp 1)",
                     test_num, log_data, log_valid);
        end else begin
            pass_count = pass_count + 1;
        end

        // Read remaining entries to verify circular order
        read_en = 1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (log_data !== 8'h03 || log_valid !== 1'b1) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Overflow read 2 - data=%h (exp 03)", test_num, log_data);
        end else begin
            pass_count = pass_count + 1;
        end

        @(posedge clk); #1;
        test_num = test_num + 1;
        if (log_data !== 8'h04 || log_valid !== 1'b1) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Overflow read 3 - data=%h (exp 04)", test_num, log_data);
        end else begin
            pass_count = pass_count + 1;
        end

        read_en = 0;
        @(posedge clk); #1;

        // Simultaneous read and write
        // First, reset and set up fresh state
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Write 2 events
        event_in = 8'hAA; event_valid = 1;
        @(posedge clk); #1;
        event_in = 8'hBB;
        @(posedge clk); #1;
        event_valid = 0;
        @(posedge clk); #1;

        check_val("Sim RW setup: count=2", {12'd0, log_count}, 16'd2);

        // Simultaneous read and write with non-empty buffer
        event_in = 8'hCC; event_valid = 1; read_en = 1;
        @(posedge clk); #1;
        event_valid = 0; read_en = 0;
        // Should have read AA, written CC, count stays at 2
        test_num = test_num + 1;
        if (log_data !== 8'hAA || log_valid !== 1'b1) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Sim RW - read data=%h (exp AA) valid=%b (exp 1)",
                     test_num, log_data, log_valid);
        end else begin
            pass_count = pass_count + 1;
        end
        check_val("Sim RW: count=2", {12'd0, log_count}, 16'd2);

        // Read remaining: should be BB, CC
        read_en = 1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (log_data !== 8'hBB || log_valid !== 1'b1) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: After sim RW read1 - data=%h (exp BB)", test_num, log_data);
        end else begin
            pass_count = pass_count + 1;
        end

        @(posedge clk); #1;
        read_en = 0;
        test_num = test_num + 1;
        if (log_data !== 8'hCC || log_valid !== 1'b1) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: After sim RW read2 - data=%h (exp CC)", test_num, log_data);
        end else begin
            pass_count = pass_count + 1;
        end

        check_val("After sim RW: count=0", {12'd0, log_count}, 16'd0);

        // Sim read+write on empty buffer: only write should happen
        event_in = 8'hDD; event_valid = 1; read_en = 1;
        @(posedge clk); #1;
        event_valid = 0; read_en = 0;
        check_val("Sim RW empty: count=1", {12'd0, log_count}, 16'd1);
        check_val("Sim RW empty: valid=0", {15'd0, log_valid}, 16'd0);

        // Read it back
        read_en = 1;
        @(posedge clk); #1;
        read_en = 0;
        test_num = test_num + 1;
        if (log_data !== 8'hDD || log_valid !== 1'b1) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Read after sim empty - data=%h (exp DD)", test_num, log_data);
        end else begin
            pass_count = pass_count + 1;
        end

        @(posedge clk); #1;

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

    initial begin
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

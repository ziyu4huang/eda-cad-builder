`timescale 1ns/1ps

module tb_sdram_ctrl_simple;

    reg clk, rst;
    reg req, rw;
    reg [15:0] addr;
    reg [7:0] wdata;
    wire [7:0] rdata;
    wire ready, busy;

    sdram_ctrl_simple uut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .rw(rw),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .ready(ready),
        .busy(busy)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_data;
        input [7:0] exp_data;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (rdata === exp_data && ready === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - rdata=%h (exp %h), ready=%b",
                         test_num, test_desc, rdata, exp_data, ready);
            end
        end
    endtask

    task check_ready;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (ready === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - ready=%b (exp 1)",
                         test_num, test_desc, ready);
            end
        end
    endtask

    task check_flag;
        input exp_val;
        input actual_val;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (actual_val === exp_val) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %b (exp %b)",
                         test_num, test_desc, actual_val, exp_val);
            end
        end
    endtask

    task wait_for_ready;
        integer timeout;
        begin
            timeout = 0;
            while (!ready && timeout < 500) begin
                @(posedge clk);
                #1;
                timeout = timeout + 1;
            end
        end
    endtask

    task do_write;
        input [15:0] a;
        input [7:0] d;
        begin
            // Wait until not busy
            while (busy) begin
                @(posedge clk); #1;
            end
            addr = a; wdata = d; rw = 1; req = 1;
            @(posedge clk); #1;
            req = 0;
            wait_for_ready;
        end
    endtask

    task do_read;
        input [15:0] a;
        begin
            while (busy) begin
                @(posedge clk); #1;
            end
            addr = a; rw = 0; req = 1;
            @(posedge clk); #1;
            req = 0;
            wait_for_ready;
        end
    endtask

    initial begin
        $display("Testing Simplified SDRAM Controller...");

        rst = 1; req = 0; rw = 0; addr = 0; wdata = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        check_flag(1'b0, busy, "Not busy after reset");
        check_flag(1'b0, ready, "Ready=0 after reset");

        rst = 0;
        @(posedge clk); #1;

        // Test: Write to row 0, column 0
        do_write(16'h0000, 8'hAA);
        check_ready("Write row0 col0 ready");
        @(posedge clk); #1;

        // Test: Read back from same location (row hit)
        do_read(16'h0000);
        check_data(8'hAA, "Read row0 col0 = 0xAA");
        @(posedge clk); #1;

        // Test: Write to same row, different column (row hit)
        do_write(16'h0001, 8'hBB);
        check_ready("Write row0 col1 ready");
        @(posedge clk); #1;

        do_write(16'h0002, 8'hCC);
        check_ready("Write row0 col2 ready");
        @(posedge clk); #1;

        // Test: Read back multiple columns (row hits)
        do_read(16'h0001);
        check_data(8'hBB, "Read row0 col1 = 0xBB");
        @(posedge clk); #1;

        do_read(16'h0002);
        check_data(8'hCC, "Read row0 col2 = 0xCC");
        @(posedge clk); #1;

        // Test: Write to different row (row miss - causes precharge + activate)
        do_write(16'h0100, 8'h11);
        check_ready("Write row1 col0 ready");
        @(posedge clk); #1;

        // Test: Read back from row 1
        do_read(16'h0100);
        check_data(8'h11, "Read row1 col0 = 0x11");
        @(posedge clk); #1;

        // Test: Go back to row 0 and verify data persisted
        do_read(16'h0000);
        check_data(8'hAA, "Read row0 col0 = 0xAA (persisted)");
        @(posedge clk); #1;

        do_read(16'h0001);
        check_data(8'hBB, "Read row0 col1 = 0xBB (persisted)");
        @(posedge clk); #1;

        // Test: Write and read back on row 2
        do_write(16'h0200, 8'hDD);
        check_ready("Write row2 col0 ready");
        @(posedge clk); #1;

        do_read(16'h0200);
        check_data(8'hDD, "Read row2 col0 = 0xDD");
        @(posedge clk); #1;

        // Test: Verify row 1 data still persisted
        do_read(16'h0100);
        check_data(8'h11, "Read row1 col0 = 0x11 (still persisted)");
        @(posedge clk); #1;

        // Test: Reset clears state
        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_flag(1'b0, busy, "Reset clears busy");
        check_flag(1'b0, ready, "Reset clears ready");
        rst = 0;
        @(posedge clk); #1;

        // After reset, row_open is cleared but mem_array retains data
        // Reading addr 0x0000 re-activates row 0 from mem_array
        // which still has 0xAA from earlier writeback
        do_read(16'h0000);
        check_data(8'hAA, "Read after reset row0 col0 = 0xAA (persisted in mem)");
        @(posedge clk); #1;

        // Write to a new row after reset
        do_write(16'h0300, 8'hEE);
        check_ready("Write after reset ready");
        @(posedge clk); #1;

        do_read(16'h0300);
        check_data(8'hEE, "Read after reset = 0xEE");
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

    // Timeout
    initial begin
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

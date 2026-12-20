`timescale 1ns/1ps

module tb_sram_ctrl;

    reg        clk;
    reg        rst;
    reg        req;
    reg        rw;
    reg  [15:0] addr;
    reg  [7:0] wdata;
    reg  [1:0] burst_len;
    wire [7:0] rdata;
    wire       rdata_valid;
    wire       ready;

    sram_ctrl uut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .rw(rw),
        .addr(addr),
        .wdata(wdata),
        .burst_len(burst_len),
        .rdata(rdata),
        .rdata_valid(rdata_valid),
        .ready(ready)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_rdata;
        input [7:0] exp_data;
        input       exp_valid;
        input       exp_ready;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (rdata === exp_data && rdata_valid === exp_valid && ready === exp_ready) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - rdata=0x%02h(exp 0x%02h) valid=%b(exp %b) ready=%b(exp %b)",
                         test_num, test_desc, rdata, exp_data, rdata_valid, exp_valid, ready, exp_ready);
            end
        end
    endtask

    task check_ready_valid;
        input       exp_valid;
        input       exp_ready;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (rdata_valid === exp_valid && ready === exp_ready) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - valid=%b(exp %b) ready=%b(exp %b)",
                         test_num, test_desc, rdata_valid, exp_valid, ready, exp_ready);
            end
        end
    endtask

    initial begin
        $display("Testing SRAM Controller...");

        // Initialize
        rst = 1; req = 0; rw = 0; addr = 0; wdata = 0; burst_len = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_rdata(8'h00, 1'b0, 1'b1, "Reset state");

        // Release reset
        rst = 0;
        @(posedge clk); #1;

        // Test: Single write (burst_len=0, 1 beat)
        req = 1; rw = 1; addr = 16'h0010; wdata = 8'hAA; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0; rw = 0; wdata = 0;
        // Write completes in 1 cycle, ready should be high again
        check_ready_valid(1'b0, 1'b1, "Single write: ready after 1 cycle");

        // Test: Single read (burst_len=0, 1 beat)
        req = 1; rw = 0; addr = 16'h0010; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0;
        // 1 cycle latency for read
        check_ready_valid(1'b0, 1'b0, "Single read: latency cycle");

        @(posedge clk); #1;
        check_rdata(8'hAA, 1'b1, 1'b1, "Single read: data=0xAA");

        @(posedge clk); #1;
        check_ready_valid(1'b0, 1'b1, "After single read: idle");

        // Test: Write to multiple addresses
        req = 1; rw = 1; addr = 16'h0000; wdata = 8'h11; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0;
        @(posedge clk); #1;

        req = 1; rw = 1; addr = 16'h0001; wdata = 8'h22; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0;
        @(posedge clk); #1;

        req = 1; rw = 1; addr = 16'h0002; wdata = 8'h33; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0;
        @(posedge clk); #1;

        // Read them back
        req = 1; rw = 0; addr = 16'h0000; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0;
        @(posedge clk); #1;
        check_rdata(8'h11, 1'b1, 1'b1, "Read addr 0 = 0x11");

        @(posedge clk); #1;

        req = 1; rw = 0; addr = 16'h0001; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0;
        @(posedge clk); #1;
        check_rdata(8'h22, 1'b1, 1'b1, "Read addr 1 = 0x22");

        @(posedge clk); #1;

        req = 1; rw = 0; addr = 16'h0002; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0;
        @(posedge clk); #1;
        check_rdata(8'h33, 1'b1, 1'b1, "Read addr 2 = 0x33");

        @(posedge clk); #1;

        // Test: Burst write (4 beats)
        req = 1; rw = 1; addr = 16'h0020; wdata = 8'hA0; burst_len = 2'b11;
        @(posedge clk); #1;
        req = 0; wdata = 8'hA1;
        check_ready_valid(1'b0, 1'b0, "Burst write: beat 1");

        @(posedge clk); #1;
        wdata = 8'hA2;
        check_ready_valid(1'b0, 1'b0, "Burst write: beat 2");

        @(posedge clk); #1;
        wdata = 8'hA3;
        check_ready_valid(1'b0, 1'b0, "Burst write: beat 3");

        @(posedge clk); #1;
        check_ready_valid(1'b0, 1'b1, "Burst write: complete, ready");

        @(posedge clk); #1;

        // Test: Burst read (4 beats)
        req = 1; rw = 0; addr = 16'h0020; burst_len = 2'b11;
        @(posedge clk); #1;
        req = 0;
        // Latency cycle
        check_ready_valid(1'b0, 1'b0, "Burst read: latency");

        @(posedge clk); #1;
        check_rdata(8'hA0, 1'b1, 1'b0, "Burst read beat 0 = 0xA0");

        @(posedge clk); #1;
        check_rdata(8'hA1, 1'b1, 1'b0, "Burst read beat 1 = 0xA1");

        @(posedge clk); #1;
        check_rdata(8'hA2, 1'b1, 1'b0, "Burst read beat 2 = 0xA2");

        @(posedge clk); #1;
        check_rdata(8'hA3, 1'b1, 1'b1, "Burst read beat 3 = 0xA3");

        @(posedge clk); #1;

        // Test: Burst write 2 beats
        req = 1; rw = 1; addr = 16'h0050; wdata = 8'hBB; burst_len = 2'b01;
        @(posedge clk); #1;
        req = 0; wdata = 8'hCC;
        @(posedge clk); #1;
        check_ready_valid(1'b0, 1'b1, "Burst 2-beat write complete");

        @(posedge clk); #1;

        // Read back 2-beat burst
        req = 1; rw = 0; addr = 16'h0050; burst_len = 2'b01;
        @(posedge clk); #1;
        req = 0;
        @(posedge clk); #1;
        check_rdata(8'hBB, 1'b1, 1'b0, "Burst 2 read beat 0 = 0xBB");

        @(posedge clk); #1;
        check_rdata(8'hCC, 1'b1, 1'b1, "Burst 2 read beat 1 = 0xCC");

        @(posedge clk); #1;

        // Test: Address wrapping (addr[7:0] used)
        req = 1; rw = 1; addr = 16'hFF00; wdata = 8'hDD; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0;
        @(posedge clk); #1;

        // Read from same effective address
        req = 1; rw = 0; addr = 16'h0100; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0;
        @(posedge clk); #1;
        check_rdata(8'hDD, 1'b1, 1'b1, "Address wrap: 0xFF00 and 0x0100 same byte");

        @(posedge clk); #1;

        // Test: req ignored when not ready
        req = 1; rw = 0; addr = 16'h0020; burst_len = 2'b11;
        @(posedge clk); #1;
        // Now not ready, send another req which should be ignored
        req = 1; rw = 1; addr = 16'h0020; wdata = 8'hFF;
        @(posedge clk); #1;
        req = 0;
        // Should still get original read data
        @(posedge clk); #1;
        @(posedge clk); #1;
        // After burst completes, addr 0x20 should still be 0xA0 (write was ignored)
        @(posedge clk); #1;

        req = 1; rw = 0; addr = 16'h0020; burst_len = 2'b00;
        @(posedge clk); #1;
        req = 0;
        @(posedge clk); #1;
        check_rdata(8'hA0, 1'b1, 1'b1, "req ignored when not ready");

        @(posedge clk); #1;

        // Test: Reset during transaction
        req = 1; rw = 0; addr = 16'h0000; burst_len = 2'b11;
        @(posedge clk); #1;
        req = 0;
        rst = 1;
        @(posedge clk); #1;
        check_rdata(8'h00, 1'b0, 1'b1, "Reset during transaction");
        rst = 0;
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
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

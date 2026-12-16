`timescale 1ns/1ps

module tb_regfile_banked;

    reg clk;
    reg rst;
    reg bank_sel;
    reg [2:0] rd_addr;
    reg [2:0] wr_addr;
    reg [15:0] wr_data;
    reg we;
    wire [15:0] rd_data;

    regfile_banked uut (
        .clk(clk),
        .rst(rst),
        .bank_sel(bank_sel),
        .rd_addr(rd_addr),
        .wr_addr(wr_addr),
        .wr_data(wr_data),
        .we(we),
        .rd_data(rd_data)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [15:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (rd_data === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %h, expected %h",
                         test_num, desc, rd_data, expected);
            end
        end
    endtask

    integer idx;

    initial begin
        $display("Testing Banked Register File...");

        // Initialize
        rst = 1; bank_sel = 0; rd_addr = 0; wr_addr = 0;
        wr_data = 0; we = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        check(16'h0000, "Reset rd_data=0");

        rst = 0;

        // Test 1: Write to bank0, addr 0
        bank_sel = 0; wr_addr = 3'd0; wr_data = 16'hCAFE; we = 1;
        rd_addr = 3'd0;
        @(posedge clk); #1;
        we = 0;

        // Read back bank0 addr 0 (need one more cycle for synchronous read)
        rd_addr = 3'd0; bank_sel = 0;
        @(posedge clk); #1;
        check(16'hCAFE, "Bank0[0] = 0xCAFE");

        // Test 2: Write to bank1, addr 0 (different value)
        bank_sel = 1; wr_addr = 3'd0; wr_data = 16'hBEEF; we = 1;
        @(posedge clk); #1;
        we = 0;

        // Read back bank1 addr 0
        rd_addr = 3'd0; bank_sel = 1;
        @(posedge clk); #1;
        check(16'hBEEF, "Bank1[0] = 0xBEEF");

        // Test 3: Verify bank0[0] is still CAFE (bank isolation)
        rd_addr = 3'd0; bank_sel = 0;
        @(posedge clk); #1;
        check(16'hCAFE, "Bank0[0] still 0xCAFE");

        // Test 4: Write to all registers in bank0
        for (idx = 0; idx < 8; idx = idx + 1) begin
            bank_sel = 0; wr_addr = idx[2:0]; wr_data = idx[15:0] + 16'h100; we = 1;
            @(posedge clk); #1;
        end
        we = 0;

        // Read all back from bank0
        for (idx = 0; idx < 8; idx = idx + 1) begin
            rd_addr = idx[2:0]; bank_sel = 0;
            @(posedge clk); #1;
            check(idx[15:0] + 16'h100, "Bank0 sequential write/read");
        end

        // Test 5: Write to all registers in bank1
        for (idx = 0; idx < 8; idx = idx + 1) begin
            bank_sel = 1; wr_addr = idx[2:0]; wr_data = idx[15:0] + 16'h200; we = 1;
            @(posedge clk); #1;
        end
        we = 0;

        // Read all back from bank1
        for (idx = 0; idx < 8; idx = idx + 1) begin
            rd_addr = idx[2:0]; bank_sel = 1;
            @(posedge clk); #1;
            check(idx[15:0] + 16'h200, "Bank1 sequential write/read");
        end

        // Test 6: Verify bank0 not corrupted by bank1 writes
        for (idx = 0; idx < 8; idx = idx + 1) begin
            rd_addr = idx[2:0]; bank_sel = 0;
            @(posedge clk); #1;
            check(idx[15:0] + 16'h100, "Bank0 isolation check");
        end

        // Test 7: Simultaneous read/write same address same bank (returns old value)
        bank_sel = 0; wr_addr = 3'd3; wr_data = 16'hAAAA; we = 1;
        rd_addr = 3'd3;
        @(posedge clk); #1;
        // rd_data should be old value (0x103)
        check(16'h0103, "Sim R/W same addr: old value");

        // Now read it again to get the new value
        we = 0;
        @(posedge clk); #1;
        check(16'hAAAA, "After sim R/W: new value 0xAAAA");

        // Test 8: we=0 should not write
        bank_sel = 0; wr_addr = 3'd5; wr_data = 16'hFFFF; we = 0;
        rd_addr = 3'd5;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check(16'h0105, "we=0 no write");

        // Test 9: Reset clears everything
        rst = 1;
        @(posedge clk); #1;
        check(16'h0000, "Reset clears rd_data");
        rst = 0;

        // Verify bank0[0] is zero after reset
        rd_addr = 3'd0; bank_sel = 0;
        @(posedge clk); #1;
        check(16'h0000, "Bank0[0] cleared after reset");

        // Verify bank1[0] is zero after reset
        rd_addr = 3'd0; bank_sel = 1;
        @(posedge clk); #1;
        check(16'h0000, "Bank1[0] cleared after reset");

        // Test 10: Write and immediately switch banks
        bank_sel = 0; wr_addr = 3'd7; wr_data = 16'h1234; we = 1;
        @(posedge clk); #1;
        bank_sel = 1; we = 0; rd_addr = 3'd7;
        @(posedge clk); #1;
        check(16'h0000, "Bank1[7] still 0 after bank0 write");

        // Read bank0[7] to confirm write landed
        bank_sel = 0; rd_addr = 3'd7;
        @(posedge clk); #1;
        check(16'h1234, "Bank0[7] = 0x1234 confirmed");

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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

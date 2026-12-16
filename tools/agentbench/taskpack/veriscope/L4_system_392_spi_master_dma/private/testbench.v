`timescale 1ns/1ps

module tb_spi_master_dma;

    reg clk, rst;
    reg start;
    reg [7:0] mem_base;
    reg [3:0] transfer_len;
    reg cpol, cpha;
    wire sclk_w;
    wire mosi;
    reg miso;
    wire ss_n;
    wire done, busy;
    wire [7:0] mem_addr;
    wire mem_re;
    reg [7:0] mem_data;

    spi_master_dma uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .mem_base(mem_base),
        .transfer_len(transfer_len),
        .cpol(cpol),
        .cpha(cpha),
        .sclk(sclk_w),
        .mosi(mosi),
        .miso(miso),
        .ss_n(ss_n),
        .done(done),
        .busy(busy),
        .mem_addr(mem_addr),
        .mem_data(mem_data),
        .mem_re(mem_re)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Memory model
    reg [7:0] mem [0:255];
    integer mi;

    initial begin
        for (mi = 0; mi < 256; mi = mi + 1) begin
            mem[mi] = mi[7:0];
        end
        mem[0] = 8'hA5;
        mem[1] = 8'h3C;
        mem[2] = 8'hFF;
        mem[3] = 8'h00;
        mem[10] = 8'h55;
        mem[11] = 8'hAA;
    end

    // Memory response
    always @(posedge clk) begin
        if (mem_re) begin
            mem_data <= mem[mem_addr];
        end
    end

    // SPI slave capture model - capture MOSI bits on correct SCLK edge
    reg [7:0] spi_captured_byte;
    reg [2:0] spi_bit_idx;
    reg sclk_prev;

    always @(posedge clk) begin
        if (rst) begin
            sclk_prev <= 1'b0;
        end else begin
            sclk_prev <= sclk_w;
        end
    end

    task check;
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

    task check_byte;
        input [7:0] exp_val;
        input [7:0] actual_val;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (actual_val === exp_val) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %h (exp %h)",
                         test_num, test_desc, actual_val, exp_val);
            end
        end
    endtask

    task wait_for_done;
        integer timeout;
        begin
            timeout = 0;
            while (!done && timeout < 2000) begin
                @(posedge clk);
                #1;
                timeout = timeout + 1;
            end
        end
    endtask

    // Capture one SPI byte (Mode 0: capture on SCLK rising edge)
    task capture_spi_byte_mode0;
        output [7:0] captured;
        integer i;
        reg [7:0] tmp;
        begin
            tmp = 8'd0;
            for (i = 7; i >= 0; i = i - 1) begin
                // Wait for rising edge of SCLK
                @(posedge sclk_w);
                #1;
                tmp[i] = mosi;
            end
            captured = tmp;
        end
    endtask

    reg [7:0] cap_byte0, cap_byte1;

    initial begin
        $display("Testing SPI Master with DMA...");

        rst = 1; start = 0; mem_base = 0; transfer_len = 0;
        cpol = 0; cpha = 0; miso = 1'b1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        check(1'b1, ss_n, "ss_n deasserted on reset");
        check(1'b0, busy, "not busy on reset");
        check(1'b0, done, "done=0 on reset");

        rst = 0;
        @(posedge clk); #1;

        // Test: Zero-length transfer
        mem_base = 8'd0; transfer_len = 4'd0; cpol = 0; cpha = 0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_for_done;
        check(1'b1, done, "Zero-len done");
        @(posedge clk); #1;
        check(1'b0, done, "Done deasserted after 1 cycle");
        @(posedge clk); #1;

        // Test: Single byte transfer in Mode 0 (CPOL=0, CPHA=0)
        // mem[0] = 0xA5
        mem_base = 8'd0; transfer_len = 4'd1; cpol = 0; cpha = 0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;

        // Wait for ss_n to go low
        while (ss_n) begin
            @(posedge clk); #1;
        end
        check(1'b0, ss_n, "ss_n asserted for transfer");
        check(1'b1, busy, "busy during transfer");

        // Capture the byte
        capture_spi_byte_mode0(cap_byte0);

        wait_for_done;
        check(1'b1, done, "1-byte transfer done");
        check_byte(8'hA5, cap_byte0, "SPI sent 0xA5 (mode 0)");
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test: Two byte transfer
        // mem[0] = 0xA5, mem[1] = 0x3C
        mem_base = 8'd0; transfer_len = 4'd2; cpol = 0; cpha = 0;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        while (ss_n) begin
            @(posedge clk); #1;
        end

        capture_spi_byte_mode0(cap_byte0);
        capture_spi_byte_mode0(cap_byte1);

        wait_for_done;
        check(1'b1, done, "2-byte transfer done");
        check_byte(8'hA5, cap_byte0, "2-byte: first byte 0xA5");
        check_byte(8'h3C, cap_byte1, "2-byte: second byte 0x3C");
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test: Transfer from different base address
        // mem[10] = 0x55
        mem_base = 8'd10; transfer_len = 4'd1; cpol = 0; cpha = 0;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        while (ss_n) begin
            @(posedge clk); #1;
        end

        capture_spi_byte_mode0(cap_byte0);

        wait_for_done;
        check(1'b1, done, "Transfer from addr 10 done");
        check_byte(8'h55, cap_byte0, "mem[10]=0x55 sent");
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test: start ignored while busy
        mem_base = 8'd0; transfer_len = 4'd1; cpol = 0; cpha = 0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        // Try to start again while busy
        check(1'b1, busy, "Busy asserted");
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_for_done;
        check(1'b1, done, "First transfer completes normally");
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test: ss_n deasserted after transfer
        check(1'b1, ss_n, "ss_n deasserted after transfer");

        // Test: Reset during transfer
        mem_base = 8'd0; transfer_len = 4'd2; cpol = 0; cpha = 0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        check(1'b1, ss_n, "Reset deasserts ss_n");
        check(1'b0, busy, "Reset clears busy");
        rst = 0;
        @(posedge clk); #1;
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

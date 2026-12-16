`timescale 1ns/1ps

module tb_dma_sg;

    reg clk, rst;
    reg start;
    reg [7:0] desc_addr;
    wire done;
    wire busy;
    wire [7:0] mem_addr;
    reg [7:0] mem_rdata;
    wire [7:0] mem_wdata;
    wire mem_we;
    wire mem_re;
    reg mem_ready;

    dma_sg uut (
        .clk(clk), .rst(rst),
        .start(start), .desc_addr(desc_addr),
        .done(done), .busy(busy),
        .mem_addr(mem_addr), .mem_rdata(mem_rdata),
        .mem_wdata(mem_wdata), .mem_we(mem_we), .mem_re(mem_re),
        .mem_ready(mem_ready)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Simulated memory (256 bytes)
    reg [7:0] memory [0:255];
    integer mi;

    // Memory model: always ready, combinational read
    always @(*) begin
        mem_rdata = 8'd0;
        mem_ready = 1'b0;
        if (mem_re) begin
            mem_rdata = memory[mem_addr];
            mem_ready = 1'b1;
        end
        if (mem_we) begin
            mem_ready = 1'b1;
        end
    end

    // Memory write on clock edge
    always @(posedge clk) begin
        if (mem_we && mem_ready) begin
            memory[mem_addr] <= mem_wdata;
        end
    end

    task wait_for_done;
        integer timeout;
        begin
            timeout = 0;
            while (done !== 1'b1 && timeout < 5000) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
            if (timeout >= 5000) begin
                test_num = test_num + 1;
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: DMA done timeout", test_num);
            end
        end
    endtask

    task check_mem;
        input [7:0] addr;
        input [7:0] exp_data;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (memory[addr] !== exp_data) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - mem[%h]=%h (exp %h)",
                         test_num, desc, addr, memory[addr], exp_data);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_signal;
        input val;
        input exp;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (val !== exp) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %b (exp %b)",
                         test_num, desc, val, exp);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing DMA Scatter-Gather...");

        rst = 1; start = 0; desc_addr = 0;
        // Clear memory
        for (mi = 0; mi < 256; mi = mi + 1) begin
            memory[mi] = 8'd0;
        end
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Check idle state
        check_signal(busy, 1'b0, "Idle: busy=0");
        check_signal(done, 1'b0, "Idle: done=0");

        // === Test: Single descriptor, copy 3 bytes ===
        // Descriptor at addr 0x00: src=0x10, dst=0x20, len=3, next=0x00 (end)
        memory[8'h00] = 8'h10;  // src_addr
        memory[8'h01] = 8'h20;  // dst_addr
        memory[8'h02] = 8'h03;  // length
        memory[8'h03] = 8'h00;  // next_ptr (end)

        // Source data at 0x10-0x12
        memory[8'h10] = 8'hAA;
        memory[8'h11] = 8'hBB;
        memory[8'h12] = 8'hCC;

        // Start DMA
        desc_addr = 8'h00;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        // Check busy
        @(posedge clk); #1;
        check_signal(busy, 1'b1, "Single desc: busy=1");

        // Wait for completion
        wait_for_done;

        // Check transferred data
        check_mem(8'h20, 8'hAA, "Single desc: dst[0]=AA");
        check_mem(8'h21, 8'hBB, "Single desc: dst[1]=BB");
        check_mem(8'h22, 8'hCC, "Single desc: dst[2]=CC");

        // Check idle after done
        @(posedge clk); #1;
        check_signal(busy, 1'b0, "Single desc: busy=0 after done");

        // === Test: Two chained descriptors ===
        // Clear destination areas
        for (mi = 8'h30; mi < 8'h40; mi = mi + 1) begin
            memory[mi] = 8'd0;
        end
        for (mi = 8'h50; mi < 8'h60; mi = mi + 1) begin
            memory[mi] = 8'd0;
        end

        // Descriptor 1 at addr 0x04: src=0x40, dst=0x30, len=2, next=0x08
        memory[8'h04] = 8'h40;  // src
        memory[8'h05] = 8'h30;  // dst
        memory[8'h06] = 8'h02;  // len
        memory[8'h07] = 8'h08;  // next -> descriptor 2

        // Descriptor 2 at addr 0x08: src=0x42, dst=0x50, len=2, next=0x00 (end)
        memory[8'h08] = 8'h42;  // src
        memory[8'h09] = 8'h50;  // dst
        memory[8'h0A] = 8'h02;  // len
        memory[8'h0B] = 8'h00;  // next (end)

        // Source data
        memory[8'h40] = 8'h11;
        memory[8'h41] = 8'h22;
        memory[8'h42] = 8'h33;
        memory[8'h43] = 8'h44;

        desc_addr = 8'h04;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_for_done;

        check_mem(8'h30, 8'h11, "Chain: desc1 dst[0]=11");
        check_mem(8'h31, 8'h22, "Chain: desc1 dst[1]=22");
        check_mem(8'h50, 8'h33, "Chain: desc2 dst[0]=33");
        check_mem(8'h51, 8'h44, "Chain: desc2 dst[1]=44");

        @(posedge clk); #1;
        check_signal(busy, 1'b0, "Chain: busy=0 after done");

        // === Test: Single byte transfer ===
        memory[8'h0C] = 8'h60;  // src
        memory[8'h0D] = 8'h70;  // dst
        memory[8'h0E] = 8'h01;  // len=1
        memory[8'h0F] = 8'h00;  // next (end)
        memory[8'h60] = 8'hFF;
        memory[8'h70] = 8'h00;

        desc_addr = 8'h0C;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_for_done;
        check_mem(8'h70, 8'hFF, "1-byte xfer: dst=FF");

        // === Test: Three chained descriptors ===
        // desc at 0xE0 -> 0xE4 -> 0xE8 -> end
        memory[8'hE0] = 8'h80;  // src
        memory[8'hE1] = 8'h90;  // dst
        memory[8'hE2] = 8'h01;  // len
        memory[8'hE3] = 8'hE4;  // next

        memory[8'hE4] = 8'h81;  // src
        memory[8'hE5] = 8'h91;  // dst
        memory[8'hE6] = 8'h01;  // len
        memory[8'hE7] = 8'hE8;  // next

        memory[8'hE8] = 8'h82;  // src
        memory[8'hE9] = 8'h92;  // dst
        memory[8'hEA] = 8'h01;  // len
        memory[8'hEB] = 8'h00;  // next (end)

        memory[8'h80] = 8'hA1;
        memory[8'h81] = 8'hB2;
        memory[8'h82] = 8'hC3;
        memory[8'h90] = 8'h00;
        memory[8'h91] = 8'h00;
        memory[8'h92] = 8'h00;

        desc_addr = 8'hE0;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_for_done;
        check_mem(8'h90, 8'hA1, "3-chain: dst0=A1");
        check_mem(8'h91, 8'hB2, "3-chain: dst1=B2");
        check_mem(8'h92, 8'hC3, "3-chain: dst2=C3");

        // === Test: Reset during operation ===
        memory[8'h00] = 8'hA0;  // src
        memory[8'h01] = 8'hB0;  // dst
        memory[8'h02] = 8'h04;  // len
        memory[8'h03] = 8'h00;  // next
        memory[8'hA0] = 8'h55;
        memory[8'hA1] = 8'h55;
        memory[8'hA2] = 8'h55;
        memory[8'hA3] = 8'h55;

        desc_addr = 8'h00;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        // Wait a few cycles then reset
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        check_signal(busy, 1'b0, "Reset: busy=0");
        check_signal(mem_re, 1'b0, "Reset: mem_re=0");
        check_signal(mem_we, 1'b0, "Reset: mem_we=0");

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

`timescale 1ns/1ps

module tb_dma_engine;

    reg clk, rst;
    reg start;
    reg [15:0] src_addr, dst_addr;
    reg [7:0] length;
    wire done, busy;
    wire [15:0] mem_addr;
    wire [7:0] mem_data_out;
    wire mem_we, mem_re;
    reg [7:0] mem_data_in;
    reg mem_ready;

    dma_engine uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .src_addr(src_addr),
        .dst_addr(dst_addr),
        .length(length),
        .done(done),
        .busy(busy),
        .mem_addr(mem_addr),
        .mem_data_in(mem_data_in),
        .mem_data_out(mem_data_out),
        .mem_we(mem_we),
        .mem_re(mem_re),
        .mem_ready(mem_ready)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Memory model - 256 bytes
    reg [7:0] mem [0:255];
    integer mi;

    initial begin
        for (mi = 0; mi < 256; mi = mi + 1) begin
            mem[mi] = mi[7:0];
        end
        // Clear destination area
        for (mi = 128; mi < 256; mi = mi + 1) begin
            mem[mi] = 8'd0;
        end
    end

    // Memory response - 1 cycle latency
    always @(posedge clk) begin
        if (rst) begin
            mem_ready <= 1'b0;
            mem_data_in <= 8'd0;
        end else begin
            mem_ready <= 1'b0;
            mem_data_in <= 8'd0;
            if (mem_re) begin
                mem_ready <= 1'b1;
                mem_data_in <= mem[mem_addr[7:0]];
            end else if (mem_we) begin
                mem_ready <= 1'b1;
                mem[mem_addr[7:0]] <= mem_data_out;
            end
        end
    end

    task check_done;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (done === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - done=%b (exp 1)",
                         test_num, test_desc, done);
            end
        end
    endtask

    task check_mem_byte;
        input [7:0] addr;
        input [7:0] exp_val;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (mem[addr] === exp_val) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - mem[%0d]=%0d (exp %0d)",
                         test_num, test_desc, addr, mem[addr], exp_val);
            end
        end
    endtask

    task wait_for_done;
        integer timeout;
        begin
            timeout = 0;
            while (!done && timeout < 500) begin
                @(posedge clk);
                #1;
                timeout = timeout + 1;
            end
        end
    endtask

    initial begin
        $display("Testing DMA Engine...");

        rst = 1; start = 0; src_addr = 0; dst_addr = 0; length = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Zero-length transfer (immediate done)
        src_addr = 16'h0000; dst_addr = 16'h0080; length = 8'd0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        check_done("Zero-length transfer done");
        @(posedge clk); #1;

        // Test 2: Single byte transfer: copy mem[0] to mem[128]
        src_addr = 16'h0000; dst_addr = 16'h0080; length = 8'd1;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_for_done;
        check_done("Single byte transfer done");
        @(posedge clk); #1;
        check_mem_byte(8'h80, 8'd0, "mem[128]=0 after copy");
        @(posedge clk); #1;

        // Test 3: 4-byte transfer: copy mem[0..3] to mem[130..133]
        // Clear destination first
        mem[130] = 0; mem[131] = 0; mem[132] = 0; mem[133] = 0;
        src_addr = 16'h0000; dst_addr = 16'h0082; length = 8'd4;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_for_done;
        check_done("4-byte transfer done");
        @(posedge clk); #1;
        check_mem_byte(8'h82, 8'd0, "mem[130]=0");
        check_mem_byte(8'h83, 8'd1, "mem[131]=1");
        check_mem_byte(8'h84, 8'd2, "mem[132]=2");
        check_mem_byte(8'h85, 8'd3, "mem[133]=3");
        @(posedge clk); #1;

        // Test 4: 8-byte transfer from address 10 to address 140
        mem[140] = 0; mem[141] = 0; mem[142] = 0; mem[143] = 0;
        mem[144] = 0; mem[145] = 0; mem[146] = 0; mem[147] = 0;
        src_addr = 16'h000A; dst_addr = 16'h008C; length = 8'd8;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_for_done;
        check_done("8-byte transfer done");
        @(posedge clk); #1;
        check_mem_byte(8'h8C, 8'd10, "mem[140]=10");
        check_mem_byte(8'h8D, 8'd11, "mem[141]=11");
        check_mem_byte(8'h93, 8'd17, "mem[147]=17");
        @(posedge clk); #1;

        // Test 5: busy flag - start during transfer should be ignored
        mem[200] = 0; mem[201] = 0;
        src_addr = 16'h0000; dst_addr = 16'h00C8; length = 8'd2;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        // Try to start another transfer while busy
        test_num = test_num + 1;
        if (busy === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: busy should be 1 during transfer", test_num);
        end
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_for_done;
        check_done("2-byte transfer completes");
        @(posedge clk); #1;
        check_mem_byte(8'hC8, 8'd0, "mem[200]=0");
        check_mem_byte(8'hC9, 8'd1, "mem[201]=1");

        // Test 6: Reset during transfer
        src_addr = 16'h0000; dst_addr = 16'h00D0; length = 8'd4;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (busy === 1'b0 && done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset clears busy/done - busy=%b, done=%b",
                     test_num, busy, done);
        end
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
        #200000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

`timescale 1ns/1ps

module tb_cache_ctrl_dm;

    reg clk, rst;
    reg [15:0] cpu_addr;
    reg [7:0] cpu_data_in;
    reg cpu_we, cpu_re;
    wire [7:0] cpu_data_out;
    wire cpu_ready;
    wire [15:0] mem_addr;
    wire [7:0] mem_data_out;
    wire mem_we, mem_re;
    reg [7:0] mem_data_in;
    reg mem_ready;

    cache_ctrl_dm uut (
        .clk(clk),
        .rst(rst),
        .cpu_addr(cpu_addr),
        .cpu_data_in(cpu_data_in),
        .cpu_we(cpu_we),
        .cpu_re(cpu_re),
        .cpu_data_out(cpu_data_out),
        .cpu_ready(cpu_ready),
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

    // Simple main memory model (256 bytes for testing)
    reg [7:0] main_mem [0:255];
    integer mi;

    initial begin
        for (mi = 0; mi < 256; mi = mi + 1) begin
            main_mem[mi] = mi[7:0];
        end
    end

    // Memory response logic: respond with 1-cycle delay
    reg mem_respond;
    always @(posedge clk) begin
        if (rst) begin
            mem_ready <= 1'b0;
            mem_data_in <= 8'd0;
            mem_respond <= 1'b0;
        end else begin
            if (mem_re && !mem_respond) begin
                mem_respond <= 1'b1;
                mem_ready <= 1'b1;
                mem_data_in <= main_mem[mem_addr[7:0]];
            end else if (mem_we && !mem_respond) begin
                mem_respond <= 1'b1;
                mem_ready <= 1'b1;
                main_mem[mem_addr[7:0]] <= mem_data_out;
            end else begin
                mem_respond <= 1'b0;
                mem_ready <= 1'b0;
            end
        end
    end

    task check_cpu_data;
        input [7:0] exp_data;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (cpu_data_out === exp_data && cpu_ready === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - data_out=%0d (exp %0d), ready=%b",
                         test_num, test_desc, cpu_data_out, exp_data, cpu_ready);
            end
        end
    endtask

    task check_ready;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (cpu_ready === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - cpu_ready=%b (exp 1)",
                         test_num, test_desc, cpu_ready);
            end
        end
    endtask

    task wait_for_ready;
        integer timeout;
        begin
            timeout = 0;
            while (!cpu_ready && timeout < 100) begin
                @(posedge clk);
                #1;
                timeout = timeout + 1;
            end
        end
    endtask

    initial begin
        $display("Testing Direct-Mapped Write-Back Cache Controller...");

        // Initialize
        rst = 1;
        cpu_addr = 16'd0;
        cpu_data_in = 8'd0;
        cpu_we = 0;
        cpu_re = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Read miss - addr 0x00, should fetch from memory
        // Memory has main_mem[0]=0, main_mem[1]=1, main_mem[2]=2, main_mem[3]=3
        cpu_addr = 16'h0000;
        cpu_re = 1;
        cpu_we = 0;
        @(posedge clk); #1;
        cpu_re = 0;
        // Wait for cache to complete miss handling (allocate 4 words)
        wait_for_ready;
        check_cpu_data(8'd0, "Read miss addr 0x00");
        @(posedge clk); #1;

        // Test 2: Read hit - addr 0x01 (same cache line as 0x00)
        cpu_addr = 16'h0001;
        cpu_re = 1;
        @(posedge clk); #1;
        cpu_re = 0;
        wait_for_ready;
        check_cpu_data(8'd1, "Read hit addr 0x01");
        @(posedge clk); #1;

        // Test 3: Read hit - addr 0x02
        cpu_addr = 16'h0002;
        cpu_re = 1;
        @(posedge clk); #1;
        cpu_re = 0;
        wait_for_ready;
        check_cpu_data(8'd2, "Read hit addr 0x02");
        @(posedge clk); #1;

        // Test 4: Read hit - addr 0x03
        cpu_addr = 16'h0003;
        cpu_re = 1;
        @(posedge clk); #1;
        cpu_re = 0;
        wait_for_ready;
        check_cpu_data(8'd3, "Read hit addr 0x03");
        @(posedge clk); #1;

        // Test 5: Write hit - write 0xAA to addr 0x01
        cpu_addr = 16'h0001;
        cpu_data_in = 8'hAA;
        cpu_we = 1;
        cpu_re = 0;
        @(posedge clk); #1;
        cpu_we = 0;
        wait_for_ready;
        check_ready("Write hit addr 0x01");
        @(posedge clk); #1;

        // Test 6: Read back the written value
        cpu_addr = 16'h0001;
        cpu_re = 1;
        @(posedge clk); #1;
        cpu_re = 0;
        wait_for_ready;
        check_cpu_data(8'hAA, "Read back written 0xAA");
        @(posedge clk); #1;

        // Test 7: Read miss on different line - addr 0x04 (line index 1)
        // Memory has main_mem[4]=4
        cpu_addr = 16'h0004;
        cpu_re = 1;
        @(posedge clk); #1;
        cpu_re = 0;
        wait_for_ready;
        check_cpu_data(8'd4, "Read miss addr 0x04");
        @(posedge clk); #1;

        // Test 8: Read miss that causes dirty write-back
        // addr 0x10 maps to line index 0 (same as 0x00), but different tag
        // Line 0 is dirty (we wrote 0xAA), so write-back should occur first
        cpu_addr = 16'h0010;
        cpu_re = 1;
        @(posedge clk); #1;
        cpu_re = 0;
        wait_for_ready;
        check_cpu_data(8'h10, "Read miss with writeback addr 0x10");
        @(posedge clk); #1;

        // Test 9: Verify write-back occurred: read back addr 0x01 from main memory
        // After dirty write-back, main_mem[1] should be 0xAA
        // First, addr 0x00 maps to line 0 again - miss, allocate from mem
        cpu_addr = 16'h0001;
        cpu_re = 1;
        @(posedge clk); #1;
        cpu_re = 0;
        wait_for_ready;
        check_cpu_data(8'hAA, "Verify writeback: addr 0x01=0xAA");
        @(posedge clk); #1;

        // Test 10: Reset clears cache
        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        // After reset, read addr 0x00 should miss again
        cpu_addr = 16'h0000;
        cpu_re = 1;
        @(posedge clk); #1;
        cpu_re = 0;
        wait_for_ready;
        check_cpu_data(8'd0, "Read after reset addr 0x00");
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

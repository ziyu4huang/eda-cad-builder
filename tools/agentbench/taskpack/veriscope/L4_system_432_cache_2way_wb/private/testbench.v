`timescale 1ns/1ps

module tb_cache_2way_wb;

    reg clk, rst;
    reg [15:0] cpu_addr;
    reg [7:0] cpu_din;
    reg cpu_we, cpu_re;
    wire [7:0] cpu_dout;
    wire cpu_ready;
    wire [15:0] mem_addr;
    reg [7:0] mem_din;
    wire [7:0] mem_dout;
    wire mem_we, mem_re;
    reg mem_ready;

    cache_2way_wb uut (
        .clk(clk), .rst(rst),
        .cpu_addr(cpu_addr), .cpu_din(cpu_din),
        .cpu_we(cpu_we), .cpu_re(cpu_re),
        .cpu_dout(cpu_dout), .cpu_ready(cpu_ready),
        .mem_addr(mem_addr), .mem_din(mem_din),
        .mem_dout(mem_dout), .mem_we(mem_we), .mem_re(mem_re),
        .mem_ready(mem_ready)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Simulated main memory (256 bytes — covers all test addresses up to 0x23)
    reg [7:0] main_mem [0:255];
    integer mi;

    // Memory model: combinational ready.
    // Use explicit sensitivity list (mem_re, mem_we, mem_addr) instead of @(*)
    // to avoid iverilog adding the entire main_mem array to the sensitivity list,
    // which would cause extreme slowdown when the array is large.
    always @(mem_re or mem_we or mem_addr) begin
        mem_din = 8'd0;
        mem_ready = 1'b0;
        if (mem_re) begin
            mem_din = main_mem[mem_addr[7:0]];
            mem_ready = 1'b1;
        end
        if (mem_we) begin
            mem_ready = 1'b1;
        end
    end

    always @(posedge clk) begin
        if (mem_we && mem_ready) begin
            main_mem[mem_addr[7:0]] <= mem_dout;
        end
    end

    task wait_ready;
        integer timeout;
        begin
            timeout = 0;
            while (cpu_ready !== 1'b1 && timeout < 500) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
            if (timeout >= 500) begin
                test_num = test_num + 1;
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: cpu_ready timeout, addr=%h", test_num, cpu_addr);
            end
        end
    endtask

    task cpu_write;
        input [15:0] addr;
        input [7:0] data;
        begin
            cpu_addr = addr;
            cpu_din = data;
            cpu_we = 1;
            cpu_re = 0;
            @(posedge clk); #1;
            if (!cpu_ready) begin
                // Wait for ready (miss path)
                cpu_we = 0;
                wait_ready;
            end
            cpu_we = 0;
            cpu_re = 0;
            @(posedge clk); #1;
        end
    endtask

    task cpu_read_check;
        input [15:0] addr;
        input [7:0] exp_data;
        input [255:0] desc;
        begin
            cpu_addr = addr;
            cpu_re = 1;
            cpu_we = 0;
            @(posedge clk); #1;
            if (!cpu_ready) begin
                cpu_re = 0;
                wait_ready;
            end
            test_num = test_num + 1;
            if (cpu_dout !== exp_data) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - addr=%h got=%h exp=%h",
                         test_num, desc, addr, cpu_dout, exp_data);
            end else begin
                pass_count = pass_count + 1;
            end
            cpu_re = 0;
            cpu_we = 0;
            @(posedge clk); #1;
        end
    endtask

    task check_mem_val;
        input [15:0] addr;
        input [7:0] exp_data;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (main_mem[addr[7:0]] !== exp_data) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - main_mem[%h]=%h exp=%h",
                         test_num, desc, addr, main_mem[addr[7:0]], exp_data);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing 2-Way Set-Associative Write-Back Cache...");

        rst = 1; cpu_addr = 0; cpu_din = 0; cpu_we = 0; cpu_re = 0;
        for (mi = 0; mi < 256; mi = mi + 1) begin
            main_mem[mi] = mi[7:0]; // Initialize memory with address-based pattern
        end
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Read miss -> fills cache line from memory
        // Address 0x0000: tag=0x000, set=0, offset=0
        // Memory should have value 0x00
        cpu_read_check(16'h0000, 8'h00, "Read miss addr=0x0000");

        // Test 2: Read hit (same line, different offset)
        cpu_read_check(16'h0001, 8'h01, "Read hit addr=0x0001");

        // Test 3: Read hit (same line)
        cpu_read_check(16'h0002, 8'h02, "Read hit addr=0x0002");
        cpu_read_check(16'h0003, 8'h03, "Read hit addr=0x0003");

        // Test 5: Write hit -> marks line dirty
        cpu_write(16'h0000, 8'hAA);

        // Test 6: Read back written data (hit)
        cpu_read_check(16'h0000, 8'hAA, "Read after write hit addr=0x0000");

        // Test 7: Read from different set (miss)
        // Address 0x0004: tag=0x000, set=1, offset=0
        cpu_read_check(16'h0004, 8'h04, "Read miss addr=0x0004 (set 1)");

        // Test 8: Fill way 1 in set 0 (different tag, same set)
        // Address 0x0010: tag=0x001, set=0, offset=0
        cpu_read_check(16'h0010, 8'h10, "Read miss addr=0x0010 (way 1, set 0)");

        // Test 9: Verify way 0 still holds data
        cpu_read_check(16'h0000, 8'hAA, "Read hit way 0 addr=0x0000 = AA");

        // Test 10: Cause eviction in set 0 (both ways full, access new tag)
        // Address 0x0020: tag=0x002, set=0, offset=0
        // LRU should point to way 1 (last accessed way 0 for addr 0x0000)
        // Way 1 has tag 0x001, which is clean -> no write-back
        cpu_read_check(16'h0020, 8'h20, "Read miss evict addr=0x0020");

        // Test 11: Verify evicted line data is gone from cache
        // addr 0x0010 should miss now (evicted from way 1)
        // But it was clean, so memory still has original data
        cpu_read_check(16'h0010, 8'h10, "Read miss re-fetch addr=0x0010");

        // Test 12: Write-back test
        // Write to addr 0x0010 (make it dirty)
        cpu_write(16'h0010, 8'hBB);
        cpu_read_check(16'h0010, 8'hBB, "Read after write addr=0x0010=BB");

        // Now cause eviction of the dirty line
        // Need another tag mapping to set 0 that will evict 0x0010's line
        // 0x0010 is tag=0x001, set=0. It's in some way.
        // 0x0000 is tag=0x000, set=0 (was evicted).
        // Read 0x0000 to fill set 0 again
        cpu_read_check(16'h0000, 8'hAA, "Fill set 0 way for wb test");
        // But wait, 0x0000 was written with 0xAA, and it might have been written back
        // on a previous eviction... Actually, when 0x0020 was fetched, the LRU pointed to
        // way 1. Way 0 had tag 0x000 (dirty from AA write). So way 1 was evicted (tag 0x001, clean).
        // Way 0 still has tag 0x000 with dirty AA.
        // Then 0x0010 fetched: tag=0x001, set=0. LRU now points to way 1 (where 0x0020 was just placed).
        // So 0x0020 gets evicted (clean). 0x0010 goes to way 1.
        // Now set 0: way 0 = tag 0x000 (dirty, AA), way 1 = tag 0x001 (dirty, BB)
        // Read 0x0000: hit on way 0! Returns 0xAA. Correct.

        // Now evict 0x0010 (tag 0x001) by bringing in tag 0x002
        // LRU should point to way 0 (just accessed for 0x0000)
        // Wait: after reading 0x0000 (way 0 hit), LRU for set 0 points to way 1 (other way)
        // No: LRU update is lru <= ~hit_way. If hit on way 0, lru becomes ~0 = 1, meaning way 1 is LRU.
        // So next eviction targets way 1, which has tag 0x001 (dirty, BB)
        // This should trigger a write-back of 0x001x to memory
        cpu_read_check(16'h0020, 8'h20, "Evict dirty line");

        // Check that main_mem[0x0010] was written back to 0xBB
        check_mem_val(16'h0010, 8'hBB, "Write-back: mem[0x0010]=BB");

        // Test 13: Read from set 2
        cpu_read_check(16'h0008, 8'h08, "Read miss set 2");

        // Test 14: Read from set 3
        cpu_read_check(16'h000C, 8'h0C, "Read miss set 3");

        // Test 15: Multiple writes then eviction
        cpu_write(16'h0008, 8'h88);
        cpu_write(16'h0009, 8'h99);
        // Read back
        cpu_read_check(16'h0008, 8'h88, "Read written set 2 off 0");
        cpu_read_check(16'h0009, 8'h99, "Read written set 2 off 1");

        // Test 17: Reset clears cache
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // After reset, read should miss and get value from main_mem
        // main_mem[0x0008] might be 0x88 from write-back, or 0x08 if not written back yet
        // Actually, the cache had dirty data at 0x0008/0x0009. Reset doesn't write back!
        // So main_mem still has original values for 0x0008 and 0x0009 = 0x08 and 0x09
        // Unless a write-back happened. Let's just check whatever is there.
        cpu_read_check(16'h0008, main_mem[8'h08], "Read after reset addr=0x0008");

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

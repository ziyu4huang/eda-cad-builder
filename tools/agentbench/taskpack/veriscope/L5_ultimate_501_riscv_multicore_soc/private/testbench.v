`timescale 1ns / 1ps

module tb_riscv_multicore_soc;

    reg clk, rst;
    wire mem_valid, mem_we;
    reg mem_ready;
    wire [31:0] mem_addr;
    wire [63:0] mem_wdata;
    reg [63:0] mem_rdata;
    wire [3:0] mem_burst_len;

    reg [7:0] external_irq;
    reg [1:0] timer_irq;

    wire [31:0] core0_pc, core1_pc;
    wire [31:0] core0_committed, core1_committed;
    wire [63:0] total_cycles;
    wire [31:0] cache_coherence_stalls;
    wire [31:0] tlb_misses, l2_cache_misses;

    integer i;
    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    riscv_multicore_soc dut(
        .clk(clk), .rst(rst),
        .mem_valid(mem_valid), .mem_ready(mem_ready),
        .mem_addr(mem_addr), .mem_wdata(mem_wdata),
        .mem_rdata(mem_rdata), .mem_we(mem_we),
        .mem_burst_len(mem_burst_len),
        .external_irq(external_irq), .timer_irq(timer_irq),
        .core0_pc(core0_pc), .core1_pc(core1_pc),
        .core0_committed(core0_committed), .core1_committed(core1_committed),
        .total_cycles(total_cycles),
        .cache_coherence_stalls(cache_coherence_stalls),
        .tlb_misses(tlb_misses), .l2_cache_misses(l2_cache_misses)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    // External memory model (8MB)
    reg [63:0] ext_mem [0:1048575];

    always @(posedge clk) begin
        mem_ready <= 1'b1;
        if (mem_valid && mem_we) begin
            // Handle 32-bit writes within 64-bit word
            if (mem_addr[2])
                ext_mem[mem_addr[22:3]][63:32] <= mem_wdata[31:0];
            else
                ext_mem[mem_addr[22:3]][31:0] <= mem_wdata[31:0];
        end
        if (mem_valid && !mem_we) begin
            mem_rdata <= ext_mem[mem_addr[22:3]];
        end
    end

    task check_pass;
        input [255:0] name;
        input cond;
        begin
            test_num = test_num + 1;
            if (cond) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, name);
            end
        end
    endtask

    // Wait N cycles
    task wait_cycles;
        input integer n;
        integer c;
        begin
            for (c = 0; c < n; c = c + 1) begin
                @(posedge clk); #1;
            end
        end
    endtask

    // Wait until a memory word has expected value (with timeout)
    // Handles 64-bit ext_mem: addr[2] selects upper or lower 32-bit half
    task wait_mem_word;
        input [31:0] addr;
        input [31:0] expected;
        input integer timeout;
        integer t;
        begin
            t = 0;
            while (t < timeout) begin
                @(posedge clk); #1;
                if (addr[2]) begin
                    if (ext_mem[addr[22:3]][63:32] === expected) t = timeout;
                    else t = t + 1;
                end else begin
                    if (ext_mem[addr[22:3]][31:0] === expected) t = timeout;
                    else t = t + 1;
                end
            end
        end
    endtask

    // Read a 32-bit word from ext_mem at byte address (handles addr[2] selection)
    function [31:0] read_mem_word;
        input [31:0] addr;
        begin
            if (addr[2])
                read_mem_word = ext_mem[addr[22:3]][63:32];
            else
                read_mem_word = ext_mem[addr[22:3]][31:0];
        end
    endfunction

    initial begin
        $display("=========================================================");
        $display("Dual-Core RISC-V SoC Comprehensive Test");
        $display("=========================================================");

        for (i = 0; i < 1048576; i = i + 1) ext_mem[i] = 64'd0;
        rst = 1; mem_ready = 1; external_irq = 0; timer_irq = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // ============ Test 1: Reset state ============
        check_pass("Reset: core0_pc=0", core0_pc === 32'h0000_0000);
        check_pass("Reset: core1_pc=0x1000", core1_pc === 32'h0000_1000);
        check_pass("Reset: core0_committed=0", core0_committed === 32'd0);
        check_pass("Reset: core1_committed=0", core1_committed === 32'd0);
        check_pass("Reset: total_cycles=0", total_cycles === 64'd0);
        check_pass("Reset: cache_coh_stalls=0", cache_coherence_stalls === 32'd0);

        // ============ Release reset and run ============
        rst = 0;
        @(posedge clk); #1;

        // ============ Test 2: Both cores start executing ============
        wait_cycles(20);
        check_pass("Core0 PC advanced", core0_pc !== 32'h0000_0000);
        check_pass("Core1 PC advanced", core1_pc !== 32'h0000_1000);

        // ============ Test 3: Core0 commits instructions ============
        wait_cycles(50);
        check_pass("Core0 committed>0", core0_committed > 32'd0);
        check_pass("Core1 committed>0", core1_committed > 32'd0);

        // ============ Test 4: Cycle counter increments ============
        check_pass("Cycle counter > 50", total_cycles > 64'd50);

        // ============ Test 5: Wait for core0 computation (sum 0..49 = 1225) ============
        // Core0 stores done flag at addr 0x2004
        wait_mem_word(32'h0000_2004, 32'd1, 5000);
        check_pass("Core0 done flag set", read_mem_word(32'h2004) === 32'd1);

        // Check core0 result: sum(0..49) = 49*50/2 = 1225 stored at 0x2000
        check_pass("Core0 sum=1225", read_mem_word(32'h2000) === 32'd1225);

        // ============ Test 6: Wait for core1 computation (sum 0..29 = 435) ============
        wait_mem_word(32'h0000_3004, 32'd1, 5000);
        check_pass("Core1 done flag set", read_mem_word(32'h3004) === 32'd1);
        check_pass("Core1 sum=435", read_mem_word(32'h3000) === 32'd435);

        // ============ Test 7: Both cores still running (spin loop) ============
        wait_cycles(100);
        check_pass("Core0 still committing", core0_committed > 32'd50);
        check_pass("Core1 still committing", core1_committed > 32'd30);

        // ============ Test 8: Performance counter checks ============
        check_pass("L2 misses > 0", l2_cache_misses > 32'd0);

        // ============ Test 9: Core0 committed reasonable IPC ============
        // At this point many cycles have passed, check core0 committed enough
        begin : ipc_check
            reg [31:0] c0_comms;
            reg [63:0] cyc;
            c0_comms = core0_committed;
            cyc = total_cycles;
            // Very loose check: at least 1 commit per 20 cycles on average
            check_pass("Core0 IPC reasonable", c0_comms * 20 > cyc[31:0]);
            check_pass("Core1 IPC reasonable", core1_committed * 20 > cyc[31:0]);
        end

        // ============ Test 10: Memory subsystem integrity ============
        // The results written by both cores should be intact
        check_pass("Mem[0x2000] intact", read_mem_word(32'h2000) === 32'd1225);
        check_pass("Mem[0x3000] intact", read_mem_word(32'h3000) === 32'd435);

        // ============ Test 11: No data corruption between cores ============
        // Core0 writes to 0x2000-0x2007, core1 to 0x3000-0x3007
        // These are different addresses, so no interference
        check_pass("Core0 data not corrupted", read_mem_word(32'h2000) === 32'd1225);
        check_pass("Core1 data not corrupted", read_mem_word(32'h3000) === 32'd435);

        // ============ Test 12: Burst length output ============
        check_pass("Burst len = 1", mem_burst_len === 4'd1);

        // ============ Test 13: Continued execution ============
        begin : cont_exec
            reg [31:0] old_c0, old_c1;
            old_c0 = core0_committed;
            old_c1 = core1_committed;
            wait_cycles(200);
            check_pass("Core0 still advancing", core0_committed > old_c0);
            check_pass("Core1 still advancing", core1_committed > old_c1);
        end

        // ============ Test 14: Spin loop detection ============
        // Both cores should be in spin loop (JAL x0, 0 at the end)
        // PC should be stable or oscillating around the JAL instruction
        begin : spin_check
            reg [31:0] pc0_a, pc0_b, pc1_a, pc1_b;
            pc0_a = core0_pc;
            pc1_a = core1_pc;
            wait_cycles(10);
            pc0_b = core0_pc;
            pc1_b = core1_pc;
            // In spin loop, PC stays at same address (JAL 0 jumps to itself)
            // Due to pipeline, PC might fluctuate by a few words
            check_pass("Core0 in spin loop", (pc0_a - pc0_b < 32'd16) || (pc0_b - pc0_a < 32'd16));
            check_pass("Core1 in spin loop", (pc1_a - pc1_b < 32'd16) || (pc1_b - pc1_a < 32'd16));
        end

        // Summary
        $display("");
        $display("=========================================================");
        $display("Test Results:");
        $display("=========================================================");
        $display("Total Cycles: %0d", total_cycles);
        $display("Core 0: PC=%h, Committed=%0d", core0_pc, core0_committed);
        $display("Core 1: PC=%h, Committed=%0d", core1_pc, core1_committed);
        $display("Cache Coherence Stalls: %0d", cache_coherence_stalls);
        $display("L2 Cache Misses: %0d", l2_cache_misses);
        $display("");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=========================================================");
        $finish;
    end

    // Timeout
    initial begin
        #50000000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

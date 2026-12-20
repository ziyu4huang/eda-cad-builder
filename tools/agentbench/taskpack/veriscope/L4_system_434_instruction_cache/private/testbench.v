`timescale 1ns/1ps

module tb_icache_8x4;

    reg clk, rst;
    reg [11:0] pc;
    wire [31:0] instr_out;
    wire hit, miss;
    wire [11:0] mem_addr;
    reg [31:0] mem_data;
    reg mem_valid;

    icache_8x4 uut (
        .clk(clk), .rst(rst),
        .pc(pc),
        .instr_out(instr_out),
        .hit(hit), .miss(miss),
        .mem_addr(mem_addr),
        .mem_data(mem_data),
        .mem_valid(mem_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_signal;
        input [31:0] actual;
        input [31:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (actual !== expected) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %h, exp %h", test_num, desc, actual, expected);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_hit_miss;
        input exp_hit;
        input exp_miss;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (hit !== exp_hit || miss !== exp_miss) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - hit=%b miss=%b, exp hit=%b miss=%b",
                         test_num, desc, hit, miss, exp_hit, exp_miss);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing Direct-Mapped Instruction Cache 8x4...");

        rst = 1; pc = 12'h000; mem_data = 32'h0; mem_valid = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Initial access should miss (cache empty)
        pc = 12'h000; // tag=0, index=0
        @(posedge clk); #1;
        check_hit_miss(1'b0, 1'b1, "First access miss");
        check_signal({20'b0, mem_addr}, {20'b0, 12'h000}, "Mem addr on miss");

        // Simulate memory response after 2 cycles
        @(posedge clk); #1;
        check_hit_miss(1'b0, 1'b0, "Stalling before mem_valid");
        mem_data = 32'hDEADBEEF;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;
        check_hit_miss(1'b1, 1'b0, "Hit after mem fill");
        check_signal(instr_out, 32'hDEADBEEF, "Instr from memory fill");

        // Test 2: Same address should now hit
        pc = 12'h000;
        @(posedge clk); #1;
        check_hit_miss(1'b1, 1'b0, "Cache hit same addr");
        check_signal(instr_out, 32'hDEADBEEF, "Instr from cache hit");

        // Test 3: Different index, should miss
        pc = 12'h004; // tag=0, index=1
        @(posedge clk); #1;
        check_hit_miss(1'b0, 1'b1, "Miss on new index");
        mem_data = 32'hCAFEBABE;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;
        check_hit_miss(1'b1, 1'b0, "Hit after fill index 1");
        check_signal(instr_out, 32'hCAFEBABE, "Instr from index 1");

        // Test 4: Access index 0 again - should still hit
        pc = 12'h000;
        @(posedge clk); #1;
        check_hit_miss(1'b1, 1'b0, "Hit index 0 still cached");
        check_signal(instr_out, 32'hDEADBEEF, "Instr index 0 still valid");

        // Test 5: Same index, different tag -> conflict miss
        pc = 12'h020; // tag=1, index=0
        @(posedge clk); #1;
        check_hit_miss(1'b0, 1'b1, "Conflict miss same index diff tag");
        mem_data = 32'h12345678;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;
        check_hit_miss(1'b1, 1'b0, "Hit after conflict fill");
        check_signal(instr_out, 32'h12345678, "Instr from conflict fill");

        // Test 6: Original address should now miss (evicted)
        pc = 12'h000;
        @(posedge clk); #1;
        check_hit_miss(1'b0, 1'b1, "Miss after eviction");
        mem_data = 32'hDEADBEEF;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;

        // Test 7: Fill all 8 cache lines
        // index 0 already filled with pc=0x000
        // index 1 already filled with pc=0x004
        // Fill index 2..7
        pc = 12'h008; // index=2
        @(posedge clk); #1;
        @(posedge clk); #1; // miss -> wait
        mem_data = 32'hAAAA0002;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;

        pc = 12'h00C; // index=3
        @(posedge clk); #1;
        mem_data = 32'hAAAA0003;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;

        pc = 12'h010; // index=4
        @(posedge clk); #1;
        mem_data = 32'hAAAA0004;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;

        pc = 12'h014; // index=5
        @(posedge clk); #1;
        mem_data = 32'hAAAA0005;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;

        pc = 12'h018; // index=6
        @(posedge clk); #1;
        mem_data = 32'hAAAA0006;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;

        pc = 12'h01C; // index=7
        @(posedge clk); #1;
        mem_data = 32'hAAAA0007;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;

        // Test 8: Verify all 8 lines hit
        pc = 12'h000;
        @(posedge clk); #1;
        check_hit_miss(1'b1, 1'b0, "All 8 lines: idx0 hit");

        pc = 12'h004;
        @(posedge clk); #1;
        check_hit_miss(1'b1, 1'b0, "All 8 lines: idx1 hit");
        check_signal(instr_out, 32'hCAFEBABE, "Idx1 data correct");

        pc = 12'h010;
        @(posedge clk); #1;
        check_hit_miss(1'b1, 1'b0, "All 8 lines: idx4 hit");
        check_signal(instr_out, 32'hAAAA0004, "Idx4 data correct");

        pc = 12'h01C;
        @(posedge clk); #1;
        check_hit_miss(1'b1, 1'b0, "All 8 lines: idx7 hit");
        check_signal(instr_out, 32'hAAAA0007, "Idx7 data correct");

        // Test 9: Reset clears cache
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        pc = 12'h000;
        @(posedge clk); #1;
        check_hit_miss(1'b0, 1'b1, "Miss after reset");

        // Test 10: Delayed memory response (3 cycles)
        @(posedge clk); #1; // stall
        check_hit_miss(1'b0, 1'b0, "Stall cycle 1");
        @(posedge clk); #1; // stall
        check_hit_miss(1'b0, 1'b0, "Stall cycle 2");
        mem_data = 32'hFACEFACE;
        mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;
        check_hit_miss(1'b1, 1'b0, "Hit after delayed response");
        check_signal(instr_out, 32'hFACEFACE, "Data after delayed response");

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

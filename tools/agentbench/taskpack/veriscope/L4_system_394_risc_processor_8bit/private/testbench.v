`timescale 1ns/1ps

module tb_risc_8bit;

    reg clk;
    reg rst;
    reg [15:0] instr_in;
    reg [7:0] data_in;
    wire [7:0] pc;
    wire [7:0] data_addr;
    wire [7:0] data_out;
    wire mem_we;
    wire mem_re;
    wire halted;

    risc_8bit uut (
        .clk(clk),
        .rst(rst),
        .instr_in(instr_in),
        .data_in(data_in),
        .pc(pc),
        .data_addr(data_addr),
        .data_out(data_out),
        .mem_we(mem_we),
        .mem_re(mem_re),
        .halted(halted)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Instruction encoding helpers
    // Format: {opcode[3:0], rd[2:0], rs[2:0], imm[5:0]}
    function [15:0] encode;
        input [3:0] op;
        input [2:0] rd;
        input [2:0] rs;
        input [5:0] im;
        begin
            encode = {op, rd, rs, im};
        end
    endfunction

    task check_signal;
        input [63:0] actual;
        input [63:0] expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %0h, expected %0h",
                         test_num, test_desc, actual, expected);
            end
        end
    endtask

    // Execute one instruction: present on FETCH cycle, wait through EXECUTE
    task exec_instr;
        input [15:0] instr;
        begin
            instr_in = instr;
            @(posedge clk); // FETCH captures instruction
            #1;
            instr_in = 16'd0; // clear for next
            @(posedge clk); // EXECUTE
            #1;
        end
    endtask

    initial begin
        $display("Testing 8-bit RISC Processor...");

        // Initialize
        rst = 1; instr_in = 16'd0; data_in = 8'd0;
        @(posedge clk); @(posedge clk);
        #1;

        // Check reset state
        check_signal({56'd0, pc}, {56'd0, 8'd0}, "Reset: PC=0");
        check_signal({63'd0, halted}, {63'd0, 1'b0}, "Reset: halted=0");
        check_signal({63'd0, mem_we}, {63'd0, 1'b0}, "Reset: mem_we=0");
        check_signal({63'd0, mem_re}, {63'd0, 1'b0}, "Reset: mem_re=0");

        rst = 0;
        @(posedge clk);
        #1;

        // Test LOADI: R0 = 42
        exec_instr(encode(4'b0001, 3'd0, 3'd0, 6'd42));
        // PC should now be 1 (after fetch incremented it)
        // After execute, PC stays at 1

        // Test LOADI: R1 = 10
        exec_instr(encode(4'b0001, 3'd1, 3'd0, 6'd10));

        // Test ADD: R2 = R0(42) + R1(10) -- but R2 is 0, so we first load R2
        // Actually ADD is Rd = Rd + Rs, so load R2 first
        exec_instr(encode(4'b0001, 3'd2, 3'd0, 6'd42)); // R2 = 42
        exec_instr(encode(4'b0010, 3'd2, 3'd1, 6'd0));  // R2 = R2 + R1 = 42 + 10 = 52

        // Test STORE: mem[R1 + 0] = R2 (mem[10] = 52)
        exec_instr(encode(4'b1000, 3'd2, 3'd1, 6'd0));
        // Check STORE outputs (they were asserted during execute, check right after)
        // Note: we are now after execute completed; mem_we was asserted during execute
        // We need to check during execute. Let me restructure.

        // Reset and do more careful step-by-step tests
        rst = 1;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        // === Test 1: LOADI R0 = 15 ===
        instr_in = encode(4'b0001, 3'd0, 3'd0, 6'd15);
        @(posedge clk); // FETCH: captures instr, PC -> 1
        #1;
        check_signal({56'd0, pc}, {56'd0, 8'd1}, "LOADI R0: PC after fetch");

        @(posedge clk); // EXECUTE: R0 = 15
        #1;

        // === Test 2: LOADI R1 = 20 ===
        instr_in = encode(4'b0001, 3'd1, 3'd0, 6'd20);
        @(posedge clk); // FETCH
        #1;
        check_signal({56'd0, pc}, {56'd0, 8'd2}, "LOADI R1: PC after fetch");
        @(posedge clk); // EXECUTE
        #1;

        // === Test 3: ADD R0 = R0 + R1 (15 + 20 = 35) ===
        instr_in = encode(4'b0010, 3'd0, 3'd1, 6'd0);
        @(posedge clk); // FETCH
        #1;
        @(posedge clk); // EXECUTE
        #1;

        // === Test 4: STORE R0 to mem[R1 + 5] = mem[25] ===
        instr_in = encode(4'b1000, 3'd0, 3'd1, 6'd5);
        @(posedge clk); // FETCH
        #1;
        check_signal({63'd0, mem_we}, {63'd0, 1'b0}, "STORE: mem_we=0 during fetch");

        @(posedge clk); // EXECUTE - mem_we should be asserted
        #1;
        check_signal({63'd0, mem_we}, {63'd0, 1'b1}, "STORE: mem_we=1 during execute");
        check_signal({56'd0, data_addr}, {56'd0, 8'd25}, "STORE: data_addr=25");
        check_signal({56'd0, data_out}, {56'd0, 8'd35}, "STORE: data_out=35 (R0)");

        // === Test 5: LOAD R2 from mem[R1 + 5] ===
        data_in = 8'd35; // Simulated memory returns 35
        instr_in = encode(4'b0111, 3'd2, 3'd1, 6'd5);
        @(posedge clk); // FETCH
        #1;
        @(posedge clk); // EXECUTE - mem_re should be asserted
        #1;
        check_signal({63'd0, mem_re}, {63'd0, 1'b1}, "LOAD: mem_re=1 during execute");
        check_signal({56'd0, data_addr}, {56'd0, 8'd25}, "LOAD: data_addr=25");

        // === Test 6: SUB R2 = R2 - R1 (35 - 20 = 15) ===
        instr_in = encode(4'b0011, 3'd2, 3'd1, 6'd0);
        @(posedge clk); // FETCH
        #1;
        @(posedge clk); // EXECUTE
        #1;

        // Verify R2 = 15 by storing it
        instr_in = encode(4'b1000, 3'd2, 3'd0, 6'd0); // STORE R2 to mem[R0+0] = mem[35]
        @(posedge clk); // FETCH
        #1;
        @(posedge clk); // EXECUTE
        #1;
        check_signal({56'd0, data_out}, {56'd0, 8'd15}, "SUB result: R2=15, stored");
        check_signal({56'd0, data_addr}, {56'd0, 8'd35}, "SUB: store addr=35 (R0)");

        // === Test 7: AND R3 ===
        exec_instr(encode(4'b0001, 3'd3, 3'd0, 6'b110011)); // R3 = 0x33 = 51
        exec_instr(encode(4'b0001, 3'd4, 3'd0, 6'b001111)); // R4 = 0x0F = 15
        exec_instr(encode(4'b0100, 3'd3, 3'd4, 6'd0));      // R3 = R3 & R4
        // R3 = 0x33 & 0x0F = 0x03 = 3
        instr_in = encode(4'b1000, 3'd3, 3'd0, 6'd0); // STORE R3
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_signal({56'd0, data_out}, {56'd0, 8'd3}, "AND: R3 & R4 = 3");

        // === Test 8: OR ===
        exec_instr(encode(4'b0001, 3'd5, 3'd0, 6'b110000)); // R5 = 0x30 = 48
        exec_instr(encode(4'b0001, 3'd6, 3'd0, 6'b000011)); // R6 = 0x03 = 3
        exec_instr(encode(4'b0101, 3'd5, 3'd6, 6'd0));      // R5 = R5 | R6 = 0x33 = 51
        instr_in = encode(4'b1000, 3'd5, 3'd0, 6'd0);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_signal({56'd0, data_out}, {56'd0, 8'd51}, "OR: R5 | R6 = 51");

        // === Test 9: XOR ===
        exec_instr(encode(4'b0001, 3'd5, 3'd0, 6'b111111)); // R5 = 63
        exec_instr(encode(4'b0001, 3'd6, 3'd0, 6'b010101)); // R6 = 21
        exec_instr(encode(4'b0110, 3'd5, 3'd6, 6'd0));      // R5 = R5 ^ R6
        // 63 ^ 21 = 0b111111 ^ 0b010101 = 0b101010 = 42
        instr_in = encode(4'b1000, 3'd5, 3'd0, 6'd0);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_signal({56'd0, data_out}, {56'd0, 8'd42}, "XOR: 63 ^ 21 = 42");

        // === Test 10: SHL ===
        exec_instr(encode(4'b0001, 3'd7, 3'd0, 6'd1)); // R7 = 1
        exec_instr(encode(4'b1011, 3'd7, 3'd0, 6'd4)); // R7 = R7 << 4 = 16
        instr_in = encode(4'b1000, 3'd7, 3'd0, 6'd0);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_signal({56'd0, data_out}, {56'd0, 8'd16}, "SHL: 1 << 4 = 16");

        // === Test 11: SHR ===
        exec_instr(encode(4'b0001, 3'd7, 3'd0, 6'd32)); // R7 = 32
        exec_instr(encode(4'b1100, 3'd7, 3'd0, 6'd3));  // R7 = R7 >> 3 = 4
        instr_in = encode(4'b1000, 3'd7, 3'd0, 6'd0);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_signal({56'd0, data_out}, {56'd0, 8'd4}, "SHR: 32 >> 3 = 4");

        // === Test 12: BEQ taken (R is zero) ===
        // First make a register zero
        exec_instr(encode(4'b0001, 3'd3, 3'd0, 6'd0)); // R3 = 0
        // Note current PC value
        // BEQ R3, offset +2 -- should branch since R3==0
        instr_in = encode(4'b1001, 3'd3, 3'd0, 6'd2);
        @(posedge clk); // FETCH: PC increments
        #1;
        // Capture PC after fetch (it incremented already)
        @(posedge clk); // EXECUTE: branch taken, PC = PC + 2
        #1;
        // PC was incremented in fetch, then modified in execute
        // Store the PC for verification later via behavior

        // === Test 13: BEQ not taken ===
        exec_instr(encode(4'b0001, 3'd3, 3'd0, 6'd5)); // R3 = 5 (non-zero)
        instr_in = encode(4'b1001, 3'd3, 3'd0, 6'd10); // BEQ R3, +10 (should NOT branch)
        @(posedge clk); // FETCH
        #1;
        begin : beq_not_taken_block
            reg [7:0] pc_after_fetch;
            pc_after_fetch = pc;
            @(posedge clk); // EXECUTE: branch not taken
            #1;
            check_signal({56'd0, pc}, {56'd0, pc_after_fetch}, "BEQ not taken: PC unchanged");
        end

        // === Test 14: BNE taken ===
        exec_instr(encode(4'b0001, 3'd4, 3'd0, 6'd7)); // R4 = 7 (non-zero)
        instr_in = encode(4'b1010, 3'd4, 3'd0, 6'd3);  // BNE R4, +3
        @(posedge clk); // FETCH
        #1;
        begin : bne_taken_block
            reg [7:0] pc_after_fetch_bne;
            pc_after_fetch_bne = pc;
            @(posedge clk); // EXECUTE: branch taken
            #1;
            check_signal({56'd0, pc}, {56'd0, pc_after_fetch_bne + 8'd3}, "BNE taken: PC = PC+3");
        end

        // === Test 15: BNE not taken ===
        exec_instr(encode(4'b0001, 3'd4, 3'd0, 6'd0)); // R4 = 0
        instr_in = encode(4'b1010, 3'd4, 3'd0, 6'd5);  // BNE R4, +5 (should NOT branch)
        @(posedge clk); // FETCH
        #1;
        begin : bne_not_taken_block
            reg [7:0] pc_after_fetch_bne2;
            pc_after_fetch_bne2 = pc;
            @(posedge clk); // EXECUTE: branch not taken
            #1;
            check_signal({56'd0, pc}, {56'd0, pc_after_fetch_bne2}, "BNE not taken: PC unchanged");
        end

        // === Test 16: NOP ===
        instr_in = encode(4'b0000, 3'd0, 3'd0, 6'd0);
        @(posedge clk); #1;
        begin : nop_block
            reg [7:0] pc_before_exec;
            pc_before_exec = pc;
            @(posedge clk); #1;
            check_signal({56'd0, pc}, {56'd0, pc_before_exec}, "NOP: PC unchanged in execute");
        end

        // === Test 17: HALT ===
        instr_in = encode(4'b1111, 3'd0, 3'd0, 6'd0);
        @(posedge clk); // FETCH
        #1;
        check_signal({63'd0, halted}, {63'd0, 1'b0}, "HALT: not halted during fetch");
        @(posedge clk); // EXECUTE
        #1;
        check_signal({63'd0, halted}, {63'd0, 1'b1}, "HALT: halted after execute");

        // === Test 18: Halted processor doesn't advance ===
        begin : halted_block
            reg [7:0] pc_halted;
            pc_halted = pc;
            @(posedge clk); @(posedge clk); @(posedge clk);
            #1;
            check_signal({56'd0, pc}, {56'd0, pc_halted}, "Halted: PC does not advance");
            check_signal({63'd0, halted}, {63'd0, 1'b1}, "Halted: stays halted");
        end

        // === Test 19: Reset from halted state ===
        rst = 1;
        @(posedge clk); @(posedge clk);
        #1;
        check_signal({56'd0, pc}, {56'd0, 8'd0}, "Reset from halt: PC=0");
        check_signal({63'd0, halted}, {63'd0, 1'b0}, "Reset from halt: halted=0");
        rst = 0;
        @(posedge clk);
        #1;

        // === Test 20: Overflow behavior (wrapping) ===
        exec_instr(encode(4'b0001, 3'd0, 3'd0, 6'd63)); // R0 = 63
        exec_instr(encode(4'b0001, 3'd1, 3'd0, 6'd63)); // R1 = 63
        exec_instr(encode(4'b0001, 3'd2, 3'd0, 6'd63)); // R2 = 63
        // R0 = R0 + R1 = 63 + 63 = 126
        exec_instr(encode(4'b0010, 3'd0, 3'd1, 6'd0));
        // R0 = R0 + R2 = 126 + 63 = 189
        exec_instr(encode(4'b0010, 3'd0, 3'd2, 6'd0));
        // R0 = R0 + R2 = 189 + 63 = 252
        exec_instr(encode(4'b0010, 3'd0, 3'd2, 6'd0));
        // R0 = R0 + R2 = 252 + 63 = 315 -> wraps to 315-256 = 59
        exec_instr(encode(4'b0010, 3'd0, 3'd2, 6'd0));
        instr_in = encode(4'b1000, 3'd0, 3'd1, 6'd0); // STORE R0
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_signal({56'd0, data_out}, {56'd0, 8'd59}, "Overflow wrap: 252+63=59 mod 256");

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

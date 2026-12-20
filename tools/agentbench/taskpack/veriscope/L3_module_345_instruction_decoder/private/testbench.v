`timescale 1ns/1ps

module tb_instr_decoder_16;

    reg  [15:0] instr;
    wire [3:0]  opcode;
    wire [2:0]  rd;
    wire [2:0]  rs1;
    wire [2:0]  rs2;
    wire [5:0]  imm;
    wire        reg_write;
    wire        mem_read;
    wire        mem_write;
    wire        branch;
    wire [2:0]  alu_op;

    instr_decoder_16 uut (
        .instr(instr),
        .opcode(opcode),
        .rd(rd),
        .rs1(rs1),
        .rs2(rs2),
        .imm(imm),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .branch(branch),
        .alu_op(alu_op)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_fields;
        input [3:0] exp_opcode;
        input [2:0] exp_rd, exp_rs1, exp_rs2;
        input [5:0] exp_imm;
        input       exp_rw, exp_mr, exp_mw, exp_br;
        input [2:0] exp_alu;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (opcode === exp_opcode && rd === exp_rd && rs1 === exp_rs1 &&
                rs2 === exp_rs2 && imm === exp_imm &&
                reg_write === exp_rw && mem_read === exp_mr &&
                mem_write === exp_mw && branch === exp_br && alu_op === exp_alu) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, test_desc);
                $display("  opcode=%b(exp %b) rd=%b(exp %b) rs1=%b(exp %b) rs2=%b(exp %b) imm=%b(exp %b)",
                         opcode, exp_opcode, rd, exp_rd, rs1, exp_rs1, rs2, exp_rs2, imm, exp_imm);
                $display("  rw=%b(exp %b) mr=%b(exp %b) mw=%b(exp %b) br=%b(exp %b) alu=%b(exp %b)",
                         reg_write, exp_rw, mem_read, exp_mr, mem_write, exp_mw, branch, exp_br, alu_op, exp_alu);
            end
        end
    endtask

    initial begin
        $display("Testing 16-bit RISC Instruction Decoder...");

        // Test 1: ADD r1, r2, r3, func=000
        // opcode=0000, rd=001, rs1=010, rs2=011, func=000
        instr = 16'b0000_001_010_011_000;
        #10;
        check_fields(4'b0000, 3'd1, 3'd2, 3'd3, 6'd0, 1'b1, 1'b0, 1'b0, 1'b0, 3'b000, "ADD r1,r2,r3 func=000");

        // Test 2: SUB r7, r0, r5, func=001
        instr = 16'b0001_111_000_101_001;
        #10;
        check_fields(4'b0001, 3'd7, 3'd0, 3'd5, 6'd0, 1'b1, 1'b0, 1'b0, 1'b0, 3'b001, "SUB r7,r0,r5 func=001");

        // Test 3: AND r3, r4, r5, func=010
        instr = 16'b0010_011_100_101_010;
        #10;
        check_fields(4'b0010, 3'd3, 3'd4, 3'd5, 6'd0, 1'b1, 1'b0, 1'b0, 1'b0, 3'b010, "AND r3,r4,r5 func=010");

        // Test 4: OR r2, r6, r7, func=011
        instr = 16'b0011_010_110_111_011;
        #10;
        check_fields(4'b0011, 3'd2, 3'd6, 3'd7, 6'd0, 1'b1, 1'b0, 1'b0, 1'b0, 3'b011, "OR r2,r6,r7 func=011");

        // Test 5: XOR r0, r1, r2, func=100
        instr = 16'b0100_000_001_010_100;
        #10;
        check_fields(4'b0100, 3'd0, 3'd1, 3'd2, 6'd0, 1'b1, 1'b0, 1'b0, 1'b0, 3'b100, "XOR r0,r1,r2 func=100");

        // Test 6: SLT r5, r3, r4, func=101
        instr = 16'b0101_101_011_100_101;
        #10;
        check_fields(4'b0101, 3'd5, 3'd3, 3'd4, 6'd0, 1'b1, 1'b0, 1'b0, 1'b0, 3'b101, "SLT r5,r3,r4 func=101");

        // Test 7: ADDI r1, r2, imm=15
        instr = 16'b0110_001_010_001111;
        #10;
        check_fields(4'b0110, 3'd1, 3'd2, 3'd0, 6'd15, 1'b1, 1'b0, 1'b0, 1'b0, 3'b000, "ADDI r1,r2,15");

        // Test 8: ANDI r3, r4, imm=63
        instr = 16'b0111_011_100_111111;
        #10;
        check_fields(4'b0111, 3'd3, 3'd4, 3'd0, 6'd63, 1'b1, 1'b0, 1'b0, 1'b0, 3'b010, "ANDI r3,r4,63");

        // Test 9: LW r5, r6, imm=10
        instr = 16'b1000_101_110_001010;
        #10;
        check_fields(4'b1000, 3'd5, 3'd6, 3'd0, 6'd10, 1'b1, 1'b1, 1'b0, 1'b0, 3'b000, "LW r5,[r6+10]");

        // Test 10: SW r7, r0, imm=20
        instr = 16'b1001_111_000_010100;
        #10;
        check_fields(4'b1001, 3'd7, 3'd0, 3'd0, 6'd20, 1'b0, 1'b0, 1'b1, 1'b0, 3'b000, "SW r7,[r0+20]");

        // Test 11: BEQ r1, r2, imm=5
        instr = 16'b1010_001_010_000101;
        #10;
        check_fields(4'b1010, 3'd1, 3'd2, 3'd0, 6'd5, 1'b0, 1'b0, 1'b0, 1'b1, 3'b001, "BEQ r1,r2,5");

        // Test 12: BNE r3, r4, imm=32
        instr = 16'b1011_011_100_100000;
        #10;
        check_fields(4'b1011, 3'd3, 3'd4, 3'd0, 6'd32, 1'b0, 1'b0, 1'b0, 1'b1, 3'b001, "BNE r3,r4,32");

        // Test 13: LUI r5, imm=42
        instr = 16'b1100_101_000_101010;
        #10;
        check_fields(4'b1100, 3'd5, 3'd0, 3'd0, 6'd42, 1'b1, 1'b0, 1'b0, 1'b0, 3'b011, "LUI r5,42");

        // Test 14: SLTI r6, r7, imm=3
        instr = 16'b1101_110_111_000011;
        #10;
        check_fields(4'b1101, 3'd6, 3'd7, 3'd0, 6'd3, 1'b1, 1'b0, 1'b0, 1'b0, 3'b101, "SLTI r6,r7,3");

        // Test 15: SLL r0, r1, r2, func=110
        instr = 16'b1110_000_001_010_110;
        #10;
        check_fields(4'b1110, 3'd0, 3'd1, 3'd2, 6'd0, 1'b1, 1'b0, 1'b0, 1'b0, 3'b110, "SLL r0,r1,r2 func=110");

        // Test 16: NOP
        instr = 16'b1111_000_000_000000;
        #10;
        check_fields(4'b1111, 3'd0, 3'd0, 3'd0, 6'd0, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, "NOP");

        // Test 17: NOP with non-zero fields (still NOP)
        instr = 16'b1111_111_111_111111;
        #10;
        check_fields(4'b1111, 3'd7, 3'd7, 3'd0, 6'd63, 1'b0, 1'b0, 1'b0, 1'b0, 3'b000, "NOP with fields");

        // Test 18: ADDI with max imm
        instr = 16'b0110_000_000_111111;
        #10;
        check_fields(4'b0110, 3'd0, 3'd0, 3'd0, 6'd63, 1'b1, 1'b0, 1'b0, 1'b0, 3'b000, "ADDI r0,r0,63");

        // Test 19: ADD with func=111
        instr = 16'b0000_100_101_110_111;
        #10;
        check_fields(4'b0000, 3'd4, 3'd5, 3'd6, 6'd0, 1'b1, 1'b0, 1'b0, 1'b0, 3'b111, "ADD r4,r5,r6 func=111");

        // Test 20: LW with max offset
        instr = 16'b1000_010_011_111111;
        #10;
        check_fields(4'b1000, 3'd2, 3'd3, 3'd0, 6'd63, 1'b1, 1'b1, 1'b0, 1'b0, 3'b000, "LW r2,[r3+63]");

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

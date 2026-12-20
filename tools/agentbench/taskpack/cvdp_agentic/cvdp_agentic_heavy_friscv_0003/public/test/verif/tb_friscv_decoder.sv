`timescale 1ns/1ps

module tb_friscv_decoder;

    parameter XLEN = 32;

    // DUT wires and regs
    reg  [XLEN-1:0] instruction;
    wire [6:0] opcode;
    wire [2:0] funct3;
    wire [6:0] funct7;
    wire [4:0] rs1, rs2, rd, zimm, shamt;
    wire [11:0] imm12, csr;
    wire [19:0] imm20;
    wire [1:0] fence;
    wire       lui, auipc, jal, jalr, branching, processing, dec_error;
    wire [5:0] sys;
    wire [3:0] pred, succ;

    // Instantiate the decoder
    friscv_decoder dut (
        .instruction(instruction),
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .zimm(zimm),
        .imm12(imm12),
        .imm20(imm20),
        .csr(csr),
        .shamt(shamt),
        .fence(fence),
        .lui(lui),
        .auipc(auipc),
        .jal(jal),
        .jalr(jalr),
        .branching(branching),
        .sys(sys),
        .processing(processing),
        .dec_error(dec_error),
        .pred(pred),
        .succ(succ)
    );

    // Task for display/validation
    task automatic print_result(string instr_name);
        $display("\nTesting %s", instr_name);
        $display("opcode = 0x%h, funct3 = 0x%h, funct7 = 0x%h, rs1 = %0d, rs2 = %0d, rd = %0d", opcode, funct3, funct7, rs1, rs2, rd);
        $display("lui = %0d, auipc = %0d, jal = %0d, jalr = %0d, branching = %0d, processing = %0d, dec_error = %0d", lui, auipc, jal, jalr, branching, processing, dec_error);
        $display("imm12 = 0x%h, imm20 = 0x%h, sys = 0x%h, fence = 0x%h", imm12, imm20, sys, fence);
    endtask

    initial begin
        // LUI: 0x000002b7 => lui x5,0
        instruction = 32'b000000000000_00010_101_011_0110111;
        #1; print_result("LUI");

        // AUIPC: 0x00000517 => auipc x10,0
        instruction = 32'b000000000000_00010_010_101_0010111;
        #1; print_result("AUIPC");

        // JAL: 0x0000006f => jal x0,0
        instruction = 32'b00000000000000000000_00000_1101111;
        #1; print_result("JAL");

        // JALR: 0x00008067 => jalr x0,x1,0
        instruction = 32'b000000000000_00001_000_00000_1100111;
        #1; print_result("JALR");

        // BEQ: 0x00a58663 => beq x11,x10,0xA
        instruction = 32'b0000000_10101_01011_000_01100_1100011;
        #1; print_result("BEQ");

        // ECALL: 0x00000073
        instruction = 32'b000000000000_00000_000_00000_1110011;
        #1; print_result("ECALL");

        // FENCE: 0x0000000f
        instruction = 32'b000000000000_00000_000_00000_0001111;
        #1; print_result("FENCE");

        // LOAD: 0x00002283 => lb x5,0(x0)
        instruction = 32'b000000000000_00000_000_00101_0000011;
        #1; print_result("LOAD LB");

        // STORE: 0x00b12023 => sw x11, 0(x2)
        instruction = 32'b0000000_01011_00010_010_00000_0100011;
        #1; print_result("STORE SW");

        // ARITHMETIC (ADDI): 0x00100093 => addi x1,x0,1
        instruction = 32'b000000000001_00000_000_00001_0010011;
        #1; print_result("ADDI");

        // ARITHMETIC (ADD): 0x002081b3 => add x3,x1,x2
        instruction = 32'b0000000_00010_00001_000_00011_0110011;
        #1; print_result("ADD");

        // Invalid opcode: 0xffffffff
        instruction = 32'hFFFFFFFF;
        #1; print_result("INVALID");

        $display("Testbench finished.");
        $finish;
    end

endmodule


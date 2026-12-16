`timescale 1ns/1ps

module tb_rv32i_core;

    reg clk, rst;
    reg [31:0] instr_in, data_in;
    wire [31:0] pc, data_addr, data_out;
    wire mem_we, mem_re, halted;

    rv32i_core uut(
        .clk(clk), .rst(rst),
        .instr_in(instr_in), .data_in(data_in),
        .pc(pc), .data_addr(data_addr), .data_out(data_out),
        .mem_we(mem_we), .mem_re(mem_re), .halted(halted)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Instruction memory (1024 words)
    reg [31:0] imem [0:1023];
    // Data memory (1024 words, byte-addressable via word access)
    reg [31:0] dmem [0:1023];

    // Combinational instruction fetch
    always @(*) instr_in = imem[pc[11:2]];
    // Combinational data read
    always @(*) data_in = dmem[data_addr[11:2]];

    // Data memory write with byte/half/word support
    always @(posedge clk) begin
        if (mem_we && !rst) begin
            case (uut.exmem_funct3)
                3'b000: begin // SB
                    case (data_addr[1:0])
                        2'b00: dmem[data_addr[11:2]][7:0]   = data_out[7:0];
                        2'b01: dmem[data_addr[11:2]][15:8]  = data_out[7:0];
                        2'b10: dmem[data_addr[11:2]][23:16] = data_out[7:0];
                        2'b11: dmem[data_addr[11:2]][31:24] = data_out[7:0];
                    endcase
                end
                3'b001: begin // SH
                    if (data_addr[1])
                        dmem[data_addr[11:2]][31:16] = data_out[15:0];
                    else
                        dmem[data_addr[11:2]][15:0]  = data_out[15:0];
                end
                default: dmem[data_addr[11:2]] = data_out; // SW
            endcase
        end
    end

    integer idx;

    // ===== Instruction encoders =====
    function [31:0] R;
        input [4:0] rd, rs1, rs2; input [2:0] f3; input [6:0] f7;
        R = {f7, rs2, rs1, f3, rd, 7'b0110011};
    endfunction
    function [31:0] I_ALU;
        input [4:0] rd, rs1; input [11:0] imm; input [2:0] f3;
        I_ALU = {imm, rs1, f3, rd, 7'b0010011};
    endfunction
    function [31:0] LOAD;
        input [4:0] rd, rs1; input [11:0] imm; input [2:0] f3;
        LOAD = {imm, rs1, f3, rd, 7'b0000011};
    endfunction
    function [31:0] STORE;
        input [4:0] rs2, rs1; input [11:0] imm; input [2:0] f3;
        STORE = {imm[11:5], rs2, rs1, f3, imm[4:0], 7'b0100011};
    endfunction
    function [31:0] BRANCH;
        input [4:0] rs1, rs2; input [12:0] imm; input [2:0] f3;
        BRANCH = {imm[12], imm[10:5], rs2, rs1, f3, imm[4:1], imm[11], 7'b1100011};
    endfunction
    function [31:0] JAL;
        input [4:0] rd; input [20:0] imm;
        JAL = {imm[20], imm[10:1], imm[11], imm[19:12], rd, 7'b1101111};
    endfunction
    function [31:0] JALR;
        input [4:0] rd, rs1; input [11:0] imm;
        JALR = {imm, rs1, 3'b000, rd, 7'b1100111};
    endfunction
    function [31:0] LUI;
        input [4:0] rd; input [19:0] imm;
        LUI = {imm, rd, 7'b0110111};
    endfunction
    function [31:0] AUIPC;
        input [4:0] rd; input [19:0] imm;
        AUIPC = {imm, rd, 7'b0010111};
    endfunction

    // Shortcuts
    `define ADD(rd,r1,r2)   R(rd,r1,r2,3'b000,7'b0000000)
    `define SUB(rd,r1,r2)   R(rd,r1,r2,3'b000,7'b0100000)
    `define SLL(rd,r1,r2)   R(rd,r1,r2,3'b001,7'b0000000)
    `define SLT(rd,r1,r2)   R(rd,r1,r2,3'b010,7'b0000000)
    `define SLTU(rd,r1,r2)  R(rd,r1,r2,3'b011,7'b0000000)
    `define XOR(rd,r1,r2)   R(rd,r1,r2,3'b100,7'b0000000)
    `define SRL(rd,r1,r2)   R(rd,r1,r2,3'b101,7'b0000000)
    `define SRA(rd,r1,r2)   R(rd,r1,r2,3'b101,7'b0100000)
    `define OR(rd,r1,r2)    R(rd,r1,r2,3'b110,7'b0000000)
    `define AND(rd,r1,r2)   R(rd,r1,r2,3'b111,7'b0000000)
    `define MUL(rd,r1,r2)   R(rd,r1,r2,3'b000,7'b0000001)
    `define MULH(rd,r1,r2)  R(rd,r1,r2,3'b001,7'b0000001)
    `define MULHSU(rd,r1,r2) R(rd,r1,r2,3'b010,7'b0000001)
    `define MULHU(rd,r1,r2) R(rd,r1,r2,3'b011,7'b0000001)
    `define DIV(rd,r1,r2)   R(rd,r1,r2,3'b100,7'b0000001)
    `define DIVU(rd,r1,r2)  R(rd,r1,r2,3'b101,7'b0000001)
    `define REM(rd,r1,r2)   R(rd,r1,r2,3'b110,7'b0000001)
    `define REMU(rd,r1,r2)  R(rd,r1,r2,3'b111,7'b0000001)
    `define ADDI(rd,r1,imm) I_ALU(rd,r1,imm,3'b000)
    `define SLTI(rd,r1,imm) I_ALU(rd,r1,imm,3'b010)
    `define SLTIU(rd,r1,imm) I_ALU(rd,r1,imm,3'b011)
    `define XORI(rd,r1,imm) I_ALU(rd,r1,imm,3'b100)
    `define ORI(rd,r1,imm)  I_ALU(rd,r1,imm,3'b110)
    `define ANDI(rd,r1,imm) I_ALU(rd,r1,imm,3'b111)
    `define SLLI(rd,r1,sh)  {7'b0000000,sh,r1,3'b001,rd,7'b0010011}
    `define SRLI(rd,r1,sh)  {7'b0000000,sh,r1,3'b101,rd,7'b0010011}
    `define SRAI(rd,r1,sh)  {7'b0100000,sh,r1,3'b101,rd,7'b0010011}
    `define LW(rd,r1,imm)   LOAD(rd,r1,imm,3'b010)
    `define LH(rd,r1,imm)   LOAD(rd,r1,imm,3'b001)
    `define LB(rd,r1,imm)   LOAD(rd,r1,imm,3'b000)
    `define LHU(rd,r1,imm)  LOAD(rd,r1,imm,3'b101)
    `define LBU(rd,r1,imm)  LOAD(rd,r1,imm,3'b100)
    `define SW(r2,r1,imm)   STORE(r2,r1,imm,3'b010)
    `define SH(r2,r1,imm)   STORE(r2,r1,imm,3'b001)
    `define SB(r2,r1,imm)   STORE(r2,r1,imm,3'b000)
    `define BEQ(r1,r2,imm)  BRANCH(r1,r2,imm,3'b000)
    `define BNE(r1,r2,imm)  BRANCH(r1,r2,imm,3'b001)
    `define BLT(r1,r2,imm)  BRANCH(r1,r2,imm,3'b100)
    `define BGE(r1,r2,imm)  BRANCH(r1,r2,imm,3'b101)
    `define BLTU(r1,r2,imm) BRANCH(r1,r2,imm,3'b110)
    `define BGEU(r1,r2,imm) BRANCH(r1,r2,imm,3'b111)

    localparam NOP    = 32'h00000013;
    localparam EBREAK = 32'h00100073;

    task reset_cpu;
        begin
            rst = 1;
            @(posedge clk); #1;
            @(posedge clk); #1;
            for (idx = 0; idx < 1024; idx = idx + 1) begin
                imem[idx] = NOP;
                dmem[idx] = 32'd0;
            end
            rst = 0;
        end
    endtask

    task run_until_halt;
        integer timeout;
        begin
            timeout = 0;
            while (!halted && timeout < 5000) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
        end
    endtask

    task check_reg;
        input [4:0] rn;
        input [31:0] expected;
        begin
            test_num = test_num + 1;
            if ((rn == 0 ? 32'd0 : uut.reg_file[rn]) === expected)
                pass_count = pass_count + 1;
            else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: x%0d = %h, expected %h", test_num, rn, uut.reg_file[rn], expected);
            end
        end
    endtask

    task check_dmem;
        input [9:0] addr;
        input [31:0] expected;
        begin
            test_num = test_num + 1;
            if (dmem[addr] === expected)
                pass_count = pass_count + 1;
            else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: dmem[%0d] = %h, expected %h", test_num, addr, dmem[addr], expected);
            end
        end
    endtask

    initial begin
        $display("Testing 5-Stage Pipelined RV32IM CPU...");

        // ============ Test 1: ADDI ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd42);
        imem[1] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd1, 32'd42);

        // ============ Test 2: ADD ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd10);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd20);
        imem[2] = NOP; // avoid forwarding complexity for basic test
        imem[3] = `ADD(5'd3, 5'd1, 5'd2);
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd30);

        // ============ Test 3: SUB ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd50);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd20);
        imem[2] = NOP;
        imem[3] = `SUB(5'd3, 5'd1, 5'd2);
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd30);

        // ============ Test 4: AND/OR/XOR ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'hFF);
        imem[1] = `ADDI(5'd2, 5'd0, 12'h0F);
        imem[2] = NOP;
        imem[3] = `AND(5'd3, 5'd1, 5'd2);
        imem[4] = `OR(5'd4, 5'd1, 5'd2);
        imem[5] = `XOR(5'd5, 5'd1, 5'd2);
        imem[6] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'h0F);
        check_reg(5'd4, 32'hFF);
        check_reg(5'd5, 32'hF0);

        // ============ Test 5: SLT/SLTU ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd5);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd10);
        imem[2] = `ADDI(5'd4, 5'd0, -12'sd1); // x4 = -1 (0xFFFFFFFF)
        imem[3] = NOP;
        imem[4] = `SLT(5'd3, 5'd1, 5'd2);    // 5 < 10 signed = 1
        imem[5] = `SLTU(5'd5, 5'd2, 5'd4);    // 10 < 0xFFFFFFFF unsigned = 1
        imem[6] = `SLT(5'd6, 5'd4, 5'd1);     // -1 < 5 signed = 1
        imem[7] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd1);
        check_reg(5'd5, 32'd1);
        check_reg(5'd6, 32'd1);

        // ============ Test 6: SLL/SRL/SRA ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd1);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd4);
        imem[2] = `ADDI(5'd4, 5'd0, -12'sd16); // x4 = 0xFFFFFFF0
        imem[3] = NOP;
        imem[4] = `SLL(5'd3, 5'd1, 5'd2);     // 1 << 4 = 16
        imem[5] = `SRL(5'd5, 5'd4, 5'd2);     // 0xFFFFFFF0 >> 4 = 0x0FFFFFFF
        imem[6] = `SRA(5'd6, 5'd4, 5'd2);     // 0xFFFFFFF0 >>> 4 = 0xFFFFFFFF
        imem[7] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd16);
        check_reg(5'd5, 32'h0FFFFFFF);
        check_reg(5'd6, 32'hFFFFFFFF);

        // ============ Test 7: I-type ALU (SLTI, SLTIU, XORI, ORI, ANDI) ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd5);
        imem[1] = NOP;
        imem[2] = `SLTI(5'd2, 5'd1, 12'd10);   // 5 < 10 = 1
        imem[3] = `SLTIU(5'd3, 5'd1, 12'd3);   // 5 < 3 unsigned = 0
        imem[4] = `XORI(5'd4, 5'd1, 12'hFF);   // 5 ^ 0xFF = 0xFA
        imem[5] = `ORI(5'd5, 5'd1, 12'hF0);    // 5 | 0xF0 = 0xF5
        imem[6] = `ANDI(5'd6, 5'd1, 12'h03);   // 5 & 3 = 1
        imem[7] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd2, 32'd1);
        check_reg(5'd3, 32'd0);
        check_reg(5'd4, 32'hFA);
        check_reg(5'd5, 32'hF5);
        check_reg(5'd6, 32'd1);

        // ============ Test 8: SLLI/SRLI/SRAI ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd1);
        imem[1] = `ADDI(5'd4, 5'd0, -12'sd8);  // 0xFFFFFFF8
        imem[2] = `SLLI(5'd2, 5'd1, 5'd8);     // 1 << 8 = 256
        imem[3] = `SRLI(5'd3, 5'd4, 5'd2);     // 0xFFFFFFF8 >> 2 = 0x3FFFFFFE
        imem[4] = `SRAI(5'd5, 5'd4, 5'd2);     // 0xFFFFFFF8 >>> 2 = 0xFFFFFFFE
        imem[5] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd2, 32'd256);
        check_reg(5'd3, 32'h3FFFFFFE);
        check_reg(5'd5, 32'hFFFFFFFE);

        // ============ Test 9: LUI ============
        reset_cpu;
        imem[0] = LUI(5'd1, 20'hDEADB);
        imem[1] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd1, 32'hDEADB000);

        // ============ Test 10: AUIPC ============
        reset_cpu;
        imem[0] = AUIPC(5'd1, 20'h00001); // pc=0, result = 0 + 0x1000 = 0x1000
        imem[1] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd1, 32'h00001000);

        // ============ Test 11: SW + LW ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd99);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd64);
        imem[2] = NOP;
        imem[3] = `SW(5'd1, 5'd2, 12'd0);
        imem[4] = NOP; // wait for store
        imem[5] = `LW(5'd3, 5'd2, 12'd0);
        imem[6] = NOP; // load-use
        imem[7] = NOP;
        imem[8] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd99);

        // ============ Test 12: SB + LB/LBU ============
        reset_cpu;
        imem[0] = LUI(5'd1, 20'h00000);
        imem[1] = `ADDI(5'd1, 5'd0, -12'sd1);  // x1 = 0xFF (as byte, sign-ext to 0xFFFFFFFF)
        imem[2] = `ADDI(5'd2, 5'd0, 12'd128);   // base addr
        imem[3] = `SB(5'd1, 5'd2, 12'd0);        // store byte 0xFF at addr 128
        imem[4] = NOP;
        imem[5] = `LB(5'd3, 5'd2, 12'd0);        // load byte sign-ext -> 0xFFFFFFFF
        imem[6] = `LBU(5'd4, 5'd2, 12'd0);       // load byte zero-ext -> 0x000000FF
        imem[7] = NOP; imem[8] = NOP;
        imem[9] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'hFFFFFFFF);
        check_reg(5'd4, 32'h000000FF);

        // ============ Test 13: SH + LH/LHU ============
        reset_cpu;
        imem[0] = LUI(5'd1, 20'hFFFFF);
        imem[1] = `ADDI(5'd1, 5'd1, 12'h234);  // x1 has lower bits 0x234, upper 0xFFFFF, = 0xFFFFF234
        imem[2] = `ADDI(5'd2, 5'd0, 12'd128);
        imem[3] = NOP;
        imem[4] = `SH(5'd1, 5'd2, 12'd0);
        imem[5] = NOP;
        imem[6] = `LH(5'd3, 5'd2, 12'd0);      // sign-ext lower 16 bits
        imem[7] = `LHU(5'd4, 5'd2, 12'd0);     // zero-ext lower 16 bits
        imem[8] = NOP; imem[9] = NOP;
        imem[10] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        // SH stores lower 16 bits of x1. x1 = 0xFFFFF234, lower 16 = 0xF234
        check_reg(5'd3, 32'hFFFFF234);  // LH sign-extends
        check_reg(5'd4, 32'h0000F234);  // LHU zero-extends

        // ============ Test 14: BEQ taken ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd5);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd5);
        imem[2] = NOP;
        imem[3] = `BEQ(5'd1, 5'd2, 13'd12); // +12 -> addr 24 = imem[6]
        imem[4] = `ADDI(5'd3, 5'd0, 12'd1); // skipped
        imem[5] = `ADDI(5'd3, 5'd0, 12'd1); // skipped
        imem[6] = `ADDI(5'd3, 5'd0, 12'd99);
        imem[7] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd99);

        // ============ Test 15: BNE taken ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd5);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd10);
        imem[2] = NOP;
        imem[3] = `BNE(5'd1, 5'd2, 13'd12); // +12 -> imem[6]
        imem[4] = `ADDI(5'd3, 5'd0, 12'd1);
        imem[5] = `ADDI(5'd3, 5'd0, 12'd1);
        imem[6] = `ADDI(5'd3, 5'd0, 12'd77);
        imem[7] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd77);

        // ============ Test 16: BLT/BGE ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, -12'sd5); // x1 = -5
        imem[1] = `ADDI(5'd2, 5'd0, 12'd3);
        imem[2] = NOP;
        imem[3] = `BLT(5'd1, 5'd2, 13'd12); // -5 < 3 -> taken, +12 -> imem[6]
        imem[4] = `ADDI(5'd3, 5'd0, 12'd1);
        imem[5] = `ADDI(5'd3, 5'd0, 12'd1);
        imem[6] = `ADDI(5'd3, 5'd0, 12'd42);
        imem[7] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd42);

        // ============ Test 17: BLTU/BGEU ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd5);
        imem[1] = `ADDI(5'd2, 5'd0, -12'sd1); // x2 = 0xFFFFFFFF (large unsigned)
        imem[2] = NOP;
        imem[3] = `BLTU(5'd1, 5'd2, 13'd12); // 5 < 0xFFFFFFFF unsigned -> taken
        imem[4] = `ADDI(5'd3, 5'd0, 12'd1);
        imem[5] = `ADDI(5'd3, 5'd0, 12'd1);
        imem[6] = `ADDI(5'd3, 5'd0, 12'd88);
        imem[7] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd88);

        // ============ Test 18: JAL ============
        reset_cpu;
        imem[0] = JAL(5'd1, 21'd12); // JAL x1, +12 -> jump to imem[3], x1=4
        imem[1] = `ADDI(5'd2, 5'd0, 12'd1); // skipped
        imem[2] = `ADDI(5'd2, 5'd0, 12'd1); // skipped
        imem[3] = `ADDI(5'd2, 5'd0, 12'd55);
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd1, 32'd4); // return addr
        check_reg(5'd2, 32'd55);

        // ============ Test 19: JALR ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd20); // x1 = 20
        imem[1] = NOP;
        imem[2] = JALR(5'd2, 5'd1, 12'd0); // JALR x2, x1, 0 -> jump to addr 20=imem[5], x2=12
        imem[3] = `ADDI(5'd3, 5'd0, 12'd1); // skipped
        imem[4] = `ADDI(5'd3, 5'd0, 12'd1); // skipped
        imem[5] = `ADDI(5'd3, 5'd0, 12'd66);
        imem[6] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd2, 32'd12); // return addr
        check_reg(5'd3, 32'd66);

        // ============ Test 20: x0 hardwired ============
        reset_cpu;
        imem[0] = `ADDI(5'd0, 5'd0, 12'd42); // write to x0
        imem[1] = `ADD(5'd1, 5'd0, 5'd0);
        imem[2] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd1, 32'd0);

        // ============ Test 21: EX→EX forwarding ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd10); // x1 = 10
        imem[1] = `ADDI(5'd2, 5'd1, 12'd5);  // x2 = x1 + 5 = 15 (needs forwarding!)
        imem[2] = `ADDI(5'd3, 5'd2, 12'd3);  // x3 = x2 + 3 = 18 (chain forwarding!)
        imem[3] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd1, 32'd10);
        check_reg(5'd2, 32'd15);
        check_reg(5'd3, 32'd18);

        // ============ Test 22: MEM→EX forwarding ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd7);  // x1 = 7
        imem[1] = NOP;                          // gap
        imem[2] = `ADDI(5'd2, 5'd1, 12'd3);  // x2 = x1 + 3 = 10 (MEM→EX forward)
        imem[3] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd2, 32'd10);

        // ============ Test 23: Load-use hazard (stall) ============
        reset_cpu;
        dmem[16] = 32'd42; // preload data at word addr 16 (byte addr 64)
        imem[0] = `ADDI(5'd1, 5'd0, 12'd64);  // x1 = 64 (addr)
        imem[1] = NOP;
        imem[2] = `LW(5'd2, 5'd1, 12'd0);     // x2 = mem[64] = 42
        imem[3] = `ADDI(5'd3, 5'd2, 12'd8);   // x3 = x2 + 8 = 50 (load-use! must stall)
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd2, 32'd42);
        check_reg(5'd3, 32'd50);

        // ============ Test 24: MUL ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd7);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd6);
        imem[2] = NOP;
        imem[3] = `MUL(5'd3, 5'd1, 5'd2); // 7*6 = 42
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd42);

        // ============ Test 25: MULH (signed high) ============
        reset_cpu;
        imem[0] = LUI(5'd1, 20'h10000); // x1 = 0x10000000
        imem[1] = `ADDI(5'd2, 5'd0, 12'd16);
        imem[2] = NOP;
        imem[3] = `MULH(5'd3, 5'd1, 5'd2); // 0x10000000 * 16 -> high 32 = 1
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd1);

        // ============ Test 26: MULHU (unsigned high) ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, -12'sd1); // x1 = 0xFFFFFFFF
        imem[1] = `ADDI(5'd2, 5'd0, 12'd2);
        imem[2] = NOP;
        imem[3] = `MULHU(5'd3, 5'd1, 5'd2); // 0xFFFFFFFF * 2 = 0x1_FFFFFFFE, high = 1
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd1);

        // ============ Test 27: DIV ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd42);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd7);
        imem[2] = NOP;
        imem[3] = `DIV(5'd3, 5'd1, 5'd2); // 42/7 = 6
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd6);

        // ============ Test 28: DIV by zero ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd42);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd0);
        imem[2] = NOP;
        imem[3] = `DIV(5'd3, 5'd1, 5'd2); // 42/0 = -1 (per spec)
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'hFFFFFFFF);

        // ============ Test 29: REM ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd43);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd7);
        imem[2] = NOP;
        imem[3] = `REM(5'd3, 5'd1, 5'd2); // 43%7 = 1
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd1);

        // ============ Test 30: DIVU/REMU ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, -12'sd1); // 0xFFFFFFFF
        imem[1] = `ADDI(5'd2, 5'd0, 12'd16);
        imem[2] = NOP;
        imem[3] = `DIVU(5'd3, 5'd1, 5'd2); // 0xFFFFFFFF / 16 = 0x0FFFFFFF
        imem[4] = `REMU(5'd4, 5'd1, 5'd2); // 0xFFFFFFFF % 16 = 15
        imem[5] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'h0FFFFFFF);
        check_reg(5'd4, 32'd15);

        // ============ Test 31: Loop sum 1..10 ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd10);  // x1 = counter = 10
        imem[1] = `ADDI(5'd2, 5'd0, 12'd0);   // x2 = sum = 0
        // Loop at imem[2]:
        imem[2] = `ADD(5'd2, 5'd2, 5'd1);      // sum += counter
        imem[3] = `ADDI(5'd1, 5'd1, -12'sd1);  // counter--
        imem[4] = BRANCH(5'd1, 5'd0, 13'h1FF8, 3'b001); // BNE x1, x0, -12
        imem[5] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd2, 32'd55); // 1+2+...+10 = 55

        // ============ Test 32: Factorial (5! = 120) ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd5);   // n = 5
        imem[1] = `ADDI(5'd2, 5'd0, 12'd1);   // result = 1
        // Loop at imem[2]:
        imem[2] = `MUL(5'd2, 5'd2, 5'd1);     // result *= n
        imem[3] = `ADDI(5'd1, 5'd1, -12'sd1); // n--
        imem[4] = BRANCH(5'd1, 5'd0, 13'h1FF8, 3'b001); // BNE back -12
        imem[5] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd2, 32'd120);

        // ============ Test 33: Back-to-back ALU (forwarding chain) ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd1);
        imem[1] = `ADDI(5'd2, 5'd1, 12'd1); // 2
        imem[2] = `ADDI(5'd3, 5'd2, 12'd1); // 3
        imem[3] = `ADDI(5'd4, 5'd3, 12'd1); // 4
        imem[4] = `ADDI(5'd5, 5'd4, 12'd1); // 5
        imem[5] = `ADD(5'd6, 5'd4, 5'd5);   // 4+5=9
        imem[6] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd5, 32'd5);
        check_reg(5'd6, 32'd9);

        // ============ Test 34: Branch not taken (fall through) ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd5);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd10);
        imem[2] = NOP;
        imem[3] = `BEQ(5'd1, 5'd2, 13'd12); // not taken (5 != 10)
        imem[4] = `ADDI(5'd3, 5'd0, 12'd33);
        imem[5] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd33);

        // ============ Test 35: BGE (signed >=) ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd10);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd10);
        imem[2] = NOP;
        imem[3] = `BGE(5'd1, 5'd2, 13'd12); // 10 >= 10 -> taken
        imem[4] = `ADDI(5'd3, 5'd0, 12'd1);
        imem[5] = `ADDI(5'd3, 5'd0, 12'd1);
        imem[6] = `ADDI(5'd3, 5'd0, 12'd44);
        imem[7] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd44);

        // ============ Test 36: BGEU (unsigned >=) ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, -12'sd1); // 0xFFFFFFFF
        imem[1] = `ADDI(5'd2, 5'd0, 12'd5);
        imem[2] = NOP;
        imem[3] = `BGEU(5'd1, 5'd2, 13'd12); // 0xFFFFFFFF >= 5 unsigned -> taken
        imem[4] = `ADDI(5'd3, 5'd0, 12'd1);
        imem[5] = `ADDI(5'd3, 5'd0, 12'd1);
        imem[6] = `ADDI(5'd3, 5'd0, 12'd55);
        imem[7] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'd55);

        // ============ Test 37: Store then load different addresses ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'hAB);   // x1 = 0xAB
        imem[1] = `ADDI(5'd2, 5'd0, 12'hCD);   // x2 = 0xCD
        imem[2] = `ADDI(5'd5, 5'd0, 12'd128);  // base = 128
        imem[3] = `SW(5'd1, 5'd5, 12'd0);       // mem[128] = 0xAB
        imem[4] = `SW(5'd2, 5'd5, 12'd4);       // mem[132] = 0xCD
        imem[5] = NOP;
        imem[6] = `LW(5'd3, 5'd5, 12'd0);       // x3 = 0xAB
        imem[7] = `LW(5'd4, 5'd5, 12'd4);       // x4 = 0xCD
        imem[8] = NOP; imem[9] = NOP;
        imem[10] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'hAB);
        check_reg(5'd4, 32'hCD);

        // ============ Test 38: Fibonacci (fib(10) = 55) ============
        reset_cpu;
        // x1=a=0, x2=b=1, x3=n=10, x4=temp
        imem[0] = `ADDI(5'd1, 5'd0, 12'd0);  // a = 0
        imem[1] = `ADDI(5'd2, 5'd0, 12'd1);  // b = 1
        imem[2] = `ADDI(5'd3, 5'd0, 12'd10); // n = 10
        // Loop at imem[3]:
        imem[3] = `ADD(5'd4, 5'd1, 5'd2);     // temp = a + b
        imem[4] = `ADD(5'd1, 5'd2, 5'd0);     // a = b (add x0)
        imem[5] = `ADD(5'd2, 5'd4, 5'd0);     // b = temp
        imem[6] = `ADDI(5'd3, 5'd3, -12'sd1); // n--
        imem[7] = BRANCH(5'd3, 5'd0, 13'h1FF0, 3'b001); // BNE -16 back to imem[3]
        imem[8] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd2, 32'd89); // after 10 iters: b = fib(11) = 89 to build large constant ============
        reset_cpu;
        imem[0] = LUI(5'd1, 20'h12345);       // x1 = 0x12345000
        imem[1] = `ADDI(5'd1, 5'd1, 12'h678); // x1 = 0x12345678
        imem[2] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd1, 32'h12345678);

        // ============ Test 40: MULHSU ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, -12'sd1); // x1 = -1 (signed)
        imem[1] = `ADDI(5'd2, 5'd0, 12'd2);   // x2 = 2 (unsigned)
        imem[2] = NOP;
        imem[3] = `MULHSU(5'd3, 5'd1, 5'd2); // signed(-1) * unsigned(2) = -2, high 32 = 0xFFFFFFFF
        imem[4] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'hFFFFFFFF);

        // ============ Test 41: DIV overflow (INT_MIN / -1) ============
        reset_cpu;
        imem[0] = LUI(5'd1, 20'h80000);       // x1 = 0x80000000 (INT_MIN)
        imem[1] = `ADDI(5'd2, 5'd0, -12'sd1); // x2 = -1
        imem[2] = NOP;
        imem[3] = `DIV(5'd3, 5'd1, 5'd2);     // INT_MIN / -1 = INT_MIN (overflow)
        imem[4] = `REM(5'd4, 5'd1, 5'd2);     // INT_MIN % -1 = 0
        imem[5] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'h80000000);
        check_reg(5'd4, 32'd0);

        // ============ Test 42: Negative ADDI ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd100);
        imem[1] = `ADDI(5'd1, 5'd1, -12'sd30); // 100 - 30 = 70
        imem[2] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd1, 32'd70);

        // ============ Test 43: Load after store to same address (forwarding through memory) ============
        reset_cpu;
        imem[0] = `ADDI(5'd1, 5'd0, 12'd200);  // base
        imem[1] = `ADDI(5'd2, 5'd0, 12'h5A);
        imem[2] = NOP;
        imem[3] = `SW(5'd2, 5'd1, 12'd0);
        imem[4] = `LW(5'd3, 5'd1, 12'd0);  // load right after store
        imem[5] = NOP; imem[6] = NOP;
        imem[7] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd3, 32'h5A);

        // ============ Test 44: Branch backward ============
        reset_cpu;
        // x1 = 3, x2 = 0; loop: x2++, x1--, if x1!=0 goto loop
        imem[0] = `ADDI(5'd1, 5'd0, 12'd3);
        imem[1] = `ADDI(5'd2, 5'd0, 12'd0);
        // imem[2] = loop:
        imem[2] = `ADDI(5'd2, 5'd2, 12'd1);   // x2++
        imem[3] = `ADDI(5'd1, 5'd1, -12'sd1); // x1--
        imem[4] = BRANCH(5'd1, 5'd0, 13'h1FF8, 3'b001); // BNE -12 -> imem[2]
        imem[5] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        check_reg(5'd2, 32'd3);

        // ============ Test 45: Bubble sort (4 elements) ============
        reset_cpu;
        // Data at byte addr 256 (word 64): 4, 2, 3, 1
        dmem[64] = 32'd4; dmem[65] = 32'd2; dmem[66] = 32'd3; dmem[67] = 32'd1;
        // x10 = base addr = 256
        imem[0] = `ADDI(5'd10, 5'd0, 12'd256);
        imem[1] = `ADDI(5'd11, 5'd0, 12'd3); // n-1 = 3 (outer loop count)
        // Outer loop (imem[2]):
        imem[2] = `ADDI(5'd12, 5'd0, 12'd0); // j = 0
        imem[3] = `ADD(5'd13, 5'd11, 5'd0);  // inner limit = outer counter
        // Inner loop (imem[4]):
        imem[4] = `SLLI(5'd14, 5'd12, 5'd2);   // offset = j * 4
        imem[5] = `ADD(5'd14, 5'd10, 5'd14);    // addr = base + offset
        imem[6] = `LW(5'd15, 5'd14, 12'd0);     // a = mem[j]
        imem[7] = `LW(5'd16, 5'd14, 12'd4);     // b = mem[j+1]
        imem[8] = NOP;
        imem[9] = `BLT(5'd15, 5'd16, 13'd20); // if a < b, skip swap, +20 -> imem[14]
        // swap:
        imem[10] = NOP;
        imem[11] = `SW(5'd16, 5'd14, 12'd0);    // mem[j] = b
        imem[12] = `SW(5'd15, 5'd14, 12'd4);    // mem[j+1] = a
        imem[13] = NOP;
        // no-swap target (imem[14]):
        imem[14] = `ADDI(5'd12, 5'd12, 12'd1); // j++
        imem[15] = BRANCH(5'd12, 5'd13, 13'h1FD4, 3'b100); // BLT j < limit, -36 -> imem[4]
        // end inner
        imem[16] = `ADDI(5'd11, 5'd11, -12'sd1); // outer--
        imem[17] = BRANCH(5'd11, 5'd0, 13'h1FC4, 3'b001); // BNE back -60 -> imem[2]
        imem[18] = EBREAK;
        @(posedge clk); #1;
        run_until_halt;
        // Sorted ascending: 1, 2, 3, 4
        check_dmem(10'd64, 32'd1);
        check_dmem(10'd65, 32'd2);
        check_dmem(10'd66, 32'd3);
        check_dmem(10'd67, 32'd4);

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED");
        $display("=================================");
        $finish;
    end

    initial begin
        #10000000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule

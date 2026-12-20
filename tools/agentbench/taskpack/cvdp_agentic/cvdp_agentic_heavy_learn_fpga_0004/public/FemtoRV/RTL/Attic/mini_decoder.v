module NrvDecoder(
    input wire [31:0] instr,
    output wire [4:0] writeBackRegId,
    output reg        writeBackEn,
    output reg [3:0]  writeBackSel, // 0001: ALU result  0010: PC+4  0100: RAM output 1000: performance counters
                                     // (4-bit one-hot is used instead of 2-bit encoding
                                     //  to lower LUT usage and critical path delay)
    output wire [4:0] inRegId1,
    output wire [4:0] inRegId2,
    output reg        aluSel, // 0: override ALU inputs with defaults (ADD), 1: use ALU config from instruction
    output reg        aluInSel1, // 0: operand 1 from register, 1: operand 1 from PC
    output reg        aluInSel2, // 0: operand 2 from register, 1: operand 2 from immediate
    output [2:0]      aluOp,
    output reg        aluQual,
    output wire       aluM, // Set high for RV32M instruction types
    output reg        isLoad,
    output reg        isStore,
    output reg        isJump,
    output reg        isBranch,
    output reg        needWaitALU,
    output reg [31:0] imm,
    output wire       error
);

    assign error = 1'b0; // Error detection is not implemented in this minimal decoder.
    assign aluM  = 1'b0; // Only RV32I instructions are supported in this simplified decoder.

    // Internal signals
    reg useRegId1FromInstr; // Determines if inRegId1 uses the instruction field or is forced to zero
    wire isShiftOperation; // Detects if the ALU operation is a shift

    // Register index extraction
    assign writeBackRegId = instr[11:7];
    assign inRegId1       = instr[19:15] & {5{useRegId1FromInstr}}; // When useRegId1FromInstr is 0, inRegId1 becomes zero
    assign inRegId2       = instr[24:20]; // Uses ALU adder efficiently by reusing inRegId2 input
    assign aluOp          = instr[14:12];

    // Extract different immediate types from instruction format
    wire [31:0] immItype = {{21{instr[31]}}, instr[30:20], 1'b0}; 
    wire [31:0] immStype = {{21{instr[31]}}, instr[30:25], instr[11:7], 1'b0}; 
    wire [31:0] immBtype = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 2'b00}; 
    wire [31:0] immJtype = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 2'b00}; 
    wire [31:0] immUtype = {instr[31], instr[30:12], {13{1'b0}}}; 

    // Shift instructions are treated specially because:
    //  - The ALU may need extra cycles for shifts
    //  - aluQual must reflect the shift type via instr[30]
    assign isShiftOperation = (aluOp == 3'b001) || (aluOp == 3'b101);

    always @(*) begin
        useRegId1FromInstr = 1'b1; // Default to using reg1 ID from instruction
        isLoad        = 1'b0;
        isStore       = 1'b0;
        isJump        = 1'b0;
        isBranch      = 1'b0;
        aluQual       = 1'b0;
        needWaitALU   = 1'b0;

        (* parallel_case, full_case *)
        casez(instr[6:2])
            5'b011?1: begin // LUI: Load Upper Immediate
                writeBackEn      = 1'b1;
                writeBackSel     = 4'b0001;
                useRegId1FromInstr = 1'b0;
                aluInSel1        = 1'b0;
                aluInSel2        = 1'b1;
                aluSel           = 1'b0;
                imm              = immUtype;
            end

            5'b001?1: begin // AUIPC: Add Upper Immediate to PC
                writeBackEn      = 1'b1;
                writeBackSel     = 4'b0001;
                useRegId1FromInstr = 1'bx;
                aluInSel1        = 1'b1;
                aluInSel2        = 1'b1;
                aluSel           = 1'b0;
                imm              = immUtype;
            end

            5'b11011: begin // JAL: Jump and Link
                writeBackEn      = 1'b1;
                writeBackSel     = 4'b0010;
                useRegId1FromInstr = 1'bx;
                aluInSel1        = 1'b1;
                aluInSel2        = 1'b1;
                aluSel           = 1'b0;
                isJump           = 1'b1;
                imm              = immJtype;
            end

            5'b11001: begin // JALR: Jump and Link Register
                writeBackEn      = 1'b1;
                writeBackSel     = 4'b0010;
                aluInSel1        = 1'b0;
                aluInSel2        = 1'b1;
                aluSel           = 1'b0;
                isJump           = 1'b1;
                imm              = immItype;
            end

            5'b110?0: begin // Branch instructions
                writeBackEn      = 1'b0;
                writeBackSel     = 4'bxxxx;
                aluInSel1        = 1'b1;
                aluInSel2        = 1'b1;
                aluSel           = 1'b0;
                isBranch         = 1'b1;
                imm              = immBtype;
            end

            5'b001?0: begin // ALU Immediate ops
                writeBackEn      = 1'b1;
                writeBackSel     = 4'b0001;
                aluInSel1        = 1'b0;
                aluInSel2        = 1'b1;
                aluQual          = isShiftOperation ? instr[30] : 1'b0;
                needWaitALU      = isShiftOperation;
                aluSel           = 1'b1;
                imm              = immItype;
            end

            5'b011?0: begin // ALU Register ops
                writeBackEn      = 1'b1;
                writeBackSel     = 4'b0001;
                aluInSel1        = 1'b0;
                aluInSel2        = 1'b0;
                aluQual          = instr[30];
                aluSel           = 1'b1;
                needWaitALU      = isShiftOperation;
                imm              = 32'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
            end

            5'b000?0: begin // Load instructions
                writeBackEn      = 1'b1;
                writeBackSel     = 4'b0100;
                aluInSel1        = 1'b0;
                aluInSel2        = 1'b1;
                aluSel           = 1'b0;
                imm              = immItype;
                isLoad           = 1'b1;
            end

            5'b010?0: begin // Store instructions
                writeBackEn      = 1'b0;
                writeBackSel     = 4'bxxxx;
                aluInSel1        = 1'b0;
                aluInSel2        = 1'b1;
                aluSel           = 1'b0;
                imm              = immStype;
                isStore          = 1'b1;
            end

            default: begin // Default case for unknown instruction types
                writeBackEn      = 1'b0;
                writeBackSel     = 4'bxxxx;
                useRegId1FromInstr = 1'bx;
                aluInSel1        = 1'bx;
                aluInSel2        = 1'bx;
                aluSel           = 1'bx;
                imm              = 32'bxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
            end
        endcase
    end

endmodule

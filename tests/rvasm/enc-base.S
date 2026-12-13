# RV32I 編碼金值 fixture — 每條由 spec 欄位手工推導(方法見 README.md)。
# 涵蓋:I 型全 funct3、R 型全 funct7/f3、load/store 全寬度、branch 全 f3(含
# 邊界 ±4KiB)、jal(含 0 偏移)、jalr、U 型、fence/fence.i/ecall/ebreak、Zicsr。
# 前 5 個錨點 = tests/serv/serv_smoke_tb.v 真機金值 + ret 慣用值 00008067。
    addi x1, x0, 5          # I   00500093(TB 金值)
    slti x2, x1, -1         # I   fff0a113
    sltiu x3, x2, 100       # I   06413193
    xori x4, x3, -2048      # I   8001c213
    ori  x5, x4, 2047       # I   7ff26293
    andi x6, x5, 85         # I   05527333
    slli x7, x6, 3          # I   00331393
    srli x8, x7, 31         # I   01f3d413
    srai x9, x8, 1          # I   4014d493
    add  x3, x1, x2         # R   002081b3(TB 金值)
    sub  x4, x3, x1         # R   40118233
    sll  x5, x4, x2         # R   002212b3
    slt  x6, x5, x3         # R   0032b333
    sltu x7, x6, x4         # R   004333b3
    xor  x8, x7, x5         # R   0053c433
    srl  x9, x8, x6         # R   006454b3
    sra  x10, x9, x7        # R   4074d533
    or   x11, x10, x8       # R   008565b3
    and  x12, x11, x9       # R   0095f633
    lb   x13, 3(x12)        #     00360683
    lh   x14, -2(x13)       #     7fe69703
    lw   x15, 64(x14)       #     04072783
    lbu  x16, 5(x15)        #     0057c803
    lhu  x17, 6(x16)        #     0068d883
    sb   x1, 1(x2)          # S   001100a3
    sh   x3, 10(x4)         # S   00321523
    sw   x5, -4(x6)         # S   fe532e23
    sw   x3, 0(x0)          # S   00302023(TB 金值)
    beq  x1, x2, 8          # B   00208463
    bne  x3, x4, -4         # B   fe419ee3
    blt  x5, x6, 16         # B   0062c863
    bge  x7, x8, 4094       # B   fe83dfe3(imm[10:5] 全 1,imm[12]=0)
    bltu x9, x10, 2         # B   00a4e163
    bgeu x11, x12, -4096    # B   80c5f063(僅 imm[12]=1)
    jal  x1, 8              # J   008000ef
    jal  x0, 0              # J   0000006f(TB 金值)
    jalr x10, x9, 16        #     01048567
    jalr x0, x1, 0          #     00008067(ret)
    lui  x8, 0x12345        # U   12345437
    auipc x9, 0xfffff       # U   fffff497
    fence                   #     0ff0000f
    fence.i                 #     0001000f
    ecall                   #     00000073
    ebreak                  #     00100073
    csrrw x1, 0x300, x2     #     300110f3
    csrrs x3, 0x340, x4     #     340221f3
    csrrwi x5, 0x305, 3     #     305152f3
    csrr x6, 0x342          #     34202373(= csrrs x6,0x342,x0)

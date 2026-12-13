# 偽指令展開(lui+addi 路徑、負數)、ABI 名、指示詞與稀疏 .org(@ 斷點)。
# 位址逐條標註;期望輸出 = expand.hex。
start:
    nop                     # 0x00 00000013
    li   a0, 5              # 0x04 00500513 addi x10,x0,5(12-bit 內 → 單條)
    li   a1, 0x12345678     # 0x08 123455b7 lui x11,0x12345
                            # 0x0c 67858593 addi x11,x11,0x678
    li   a2, -2049          # 0x10 fffff637 lui x12,0xfffff
                            # 0x14 7ff60613 addi x12,x12,2047(負數 hi/lo 切法)
    mv   a3, a0             # 0x18 00050693 addi x13,x10,0
    not  t0, a0             # 0x1c fff54293 xori x5,x10,-1
    neg  t1, a1             # 0x20 40580333 sub x6,x0,x11
    seqz s1, a0             # 0x24 00153493 sltiu x9,x10,1(s1=x9)
    snez s2, a0             # 0x28 00a03933 sltu x18,x0,x10(s2=x18)
    sltz s3, a2             # 0x2c 000629b3 slt x19,x12,x0(s3=x19)
    call done               # 0x30 00000097 auipc x1,0(delta=8)
                            # 0x34 008080e7 jalr x1,8(x1)
done:
    ret                     # 0x38 00008067
    .word 0xdeadbeef        # 0x3c
    .word 1, 2              # 0x40, 0x44
    .byte 0x7f, -1          # 0x48, 0x49
    .half 0x8001            # 0x4a(LE:01 80)→ word@0x48 = 8001ff7f
    .align 3                # → 0x50
    .ascii "AB\n"           # 0x50..0x52
    .asciz "C"              # 0x53, 0x54(00)→ words 430a4241 / 00000000
    .org 0x100
    .word 0x123             # @40(稀疏斷點)

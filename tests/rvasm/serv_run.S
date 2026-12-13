# D1 e2e:SERV(RV32E bit-serial)執行 rvasm 產出 — 迴圈求和 1..5(分支/負立即/
# 往返跳躍實跑)+ lui 常數 0x1000 → dbus 寫出 0x100F @ 0 → TB 判 PASS。
# 位址:0x00 li / 0x04 li / 0x08 lui / loop=0x0c beq / 0x10 add / 0x14 addi /
#       0x18 j(回 -12)/ done=0x1c add / 0x20 sw / 0x24 j hang / hang=0x28 j(自跳)
    li   t0, 0           # 0x00 addi x5,x0,0
    li   t1, 5           # 0x04 addi x6,x0,5
    lui  t2, 1           # 0x08 lui x7,1(= 0x1000;真指令,不經 li 展開)
loop:
    beq  t1, zero, done  # 0x0c off=+16
    add  t0, t0, t1      # 0x10
    addi t1, t1, -1      # 0x14
    j    loop            # 0x18 off=-12
done:
    add  t0, t0, t2      # 0x1c
    sw   t0, 0(zero)     # 0x20 dbus 寫出 0x100F @ 0
    j    hang            # 0x24 off=+4
hang:
    j    hang            # 0x28 自跳

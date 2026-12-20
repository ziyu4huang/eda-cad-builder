# SERV 煙囪程式組語版(= tests/serv/serv_smoke_tb.v inline 5 條,真機金值):
# x1+x2 = 12 寫到 0(x0)→ TB 判 PASS。用數字暫存器名與 TB 金值一一對應。
    addi x1, x0, 5
    addi x2, x0, 7
    add  x3, x1, x2
    sw   x3, 0(x0)
hang:
    j    hang

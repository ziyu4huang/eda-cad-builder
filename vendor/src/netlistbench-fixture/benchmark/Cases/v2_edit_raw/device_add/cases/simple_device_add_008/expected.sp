* simple_device_add_008
* source_path=corpus/db/simple/134.sp
M1 IB1 IB1 net10 VSS NMOS W=360n L=130n
M0 VOUT1 IB1 net6 VSS NMOS W=960n L=1u
R3 net11 VIN1 390
R2 VDD VOUT1 10k
R1 net10 VSS 4.7k
R0 net6 VSS 100k
C0 net6 net11 2p
R100 net6 VDD 2e4
.end

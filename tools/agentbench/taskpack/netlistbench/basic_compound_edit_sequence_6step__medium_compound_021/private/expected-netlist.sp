* medium_compound_021
* source_path=corpus/db/medium/2833.sp
M0 VOUT1 nete net13 nete NMOS W=720n L=130n
M1 net11 net12 net13 nete NMOS W=960n L=360n
M2 net13 net1005 nete nete NMOS W=1.44u L=250n
M100 net11 net18 net19 VDD PMOS w=4u l=0.18u
M4 VOUT1 net18 net20 VDD PMOS W=960n L=720n
M5 net20 net11 VDD VDD PMOS W=720n L=500n
M7 net1005 net1005 nete nete NMOS W=1.92u L=720n
M8 net1005 net1006 VDD VDD PMOS W=720n L=250n
M9 net1006 VB1 nete nete NMOS W=2.88u L=180n
M10 net010 VB1 nete nete NMOS W=1.44u L=360n
M11 net1006 net1006 VDD ctrl_9493b7 PMOS W=1.44u L=180n
M12 VB1 net1006 VDD VDD PMOS W=2.88u L=720n
R0 VB1 net010 1k
M13 VIN1 VCLK1 net11 nete NMOS W=960n L=250n
M14 net11 VCLK2 net12 nete NMOS W=3.84u L=720n
C0 net12 VOUT1 100f
C1 net11 nete 20f
R100 ctrl_9493b7 VCLK1 10k
.end

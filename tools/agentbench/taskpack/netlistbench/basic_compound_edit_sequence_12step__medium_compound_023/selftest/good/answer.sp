* medium_compound_023
* source_path=corpus/db/medium/2966.sp
M0 VOUT1 net1005 netv netv NMOS W=1.44u L=360n
M1 net011 netv net16 netv NMOS W=360n L=180n
M2 net07 net12 net16 netv NMOS W=2.88u L=130n
M4 net011 net07 VDD VDD PMOS w=2u L=130n
M5 net07 net07 VDD VDD PMOS w=1e-6 L=250n
M6 VOUT1 net011 VDD VDD PMOS w=0.0000005 L=500n
C0 netv net011 50f
M7 VB1 net1005 netv netv NMOS W=5.76u L=360n
M10 net1005 net1006 ctrl_1cfd51 VDD PMOS W=7.68u L=720n
R0 VDD net6 82k
R1 net1006 netv 180
M11 net1006 net1006 net6 VDD PMOS W=2.88u l=2.4e-7
M12 VIN1 VCLK1 net11 netv NMOS W=720n L=360n
M13 net11 VCLK2 net12 netv NMOS W=5.76u L=500n
L100 net12 VOUT1 22n
C2 net11 netv 50f
I100 VOUT1 VIN1 DC 20u
.end

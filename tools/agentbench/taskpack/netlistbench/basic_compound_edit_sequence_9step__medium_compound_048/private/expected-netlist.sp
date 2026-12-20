* medium_compound_048
* source_path=corpus/db/medium/2885.sp
M0 VOUT1 net12 net11 net18 PMOS W=7.68u L=130n
M3 VOUT1 net17 net20 VSS NMOS w=1u L=720n
M4 net13 net17 net19 VSS NMOS W=1.92u L=720n
M5 net20 net13 ctrl_120fb5 VSS NMOS W=360n L=500n
M100 net19 net13 VSS VSS NMOS w=0.8u l=2.4e-7
M8 net1004 nete VSS VSS NMOS W=1.92u L=250n
M10 net1004 net1004 VDD VDD PMOS W=3.84u L=720n
R0 VDD nete 820
M11 nete nete VSS VSS NMOS W=5.76u L=1u
M12 VIN1 VCLK1 net11 VSS NMOS W=360n L=720n
M13 net11 VCLK2 net12 VSS NMOS W=2.88u L=500n
C100 net12 VOUT1 10p
C1 net11 VSS 1p
.end

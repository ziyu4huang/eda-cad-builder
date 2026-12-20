* medium_compound_047
* source_path=corpus/db/medium/3434.sp
M0 VOUT1 net23 net11 net18 PMOS W=3.84u L=250n
M1 net13 nets net11 net18 PMOS W=720n L=130n
M2 net11 net1004 VDD VDD PMOS W=480n L=1u
M3 VOUT1 net17 net20 nets NMOS W=360n L=130n
M4 net13 net17 net19 nets NMOS W=960n L=720n
M5 net20 net13 nets nets NMOS W=7.68u L=250n
M6 net19 net13 nets nets NMOS W=720n L=720n
M7 net1004 net1007 nets nets NMOS W=720n L=720n
M100 net1004 net1004 VDD VDD PMOS w=2e-6 l=0.5u
M9 VB1 VB1 VDD net20 PMOS W=2.88u L=500n
M10 net1007 VB1 VDD VDD PMOS W=960n l=0.00000024
R0 net15 nets 82k
M11 net1007 net1007 nets nets NMOS W=1.44u L=1u
M12 VB1 net1007 net15 nets NMOS W=480n L=250n
M13 VIN1 VCLK1 net21 nets NMOS W=7.68u L=130n
M14 net22 VCLK2 net23 nets NMOS W=720n L=1u
M15 net22 VCLK1 nets nets NMOS W=360n L=360n
M16 net21 VCLK2 nets nets NMOS W=360n L=1u
C0 net23 VOUT1 2p
R100 net21 net22 17
.end

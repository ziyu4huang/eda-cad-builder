* medium_compound_047
* source_path=corpus/db/medium/3434.sp
M102 VOUT1 net23 net11 net18 NMOS w=2e-6 l=2.4e-7
M1 net13 ctrl_9514e1 net11 net18 PMOS W=720n L=130n
M2 net11 netd VDD VDD PMOS W=480n L=1u
M3 VOUT1 net17 net20 VSS NMOS W=360n L=130n
M101 net20 net13 VSS VSS PMOS w=8u l=0.5u
M7 netd net1007 VSS VSS NMOS W=720n L=720n
M8 netd netd VDD VDD PMOS W=3.84u L=500n
M9 nete nete VDD VDD PMOS W=2.88u L=500n
M10 net1007 nete VDD VDD PMOS W=960n L=180n
R0 net15 VSS 82k
M12 nete net1007 net15 VSS NMOS W=480n L=250n
M103 VIN1 VCLK1 net21 VSS PMOS w=8u l=0.24u
M100 net22 VCLK2 net23 VSS NMOS w=0.35u l=2.4e-7
M104 net22 VCLK1 VSS VSS NMOS w=8u l=0.35u
M16 net21 VCLK2 VSS VSS NMOS W=360n L=1u
C0 net23 VOUT1 2p
C1 net22 net21 10p
C100 net15 net17 3p
.end

* medium_compound_028
* source_path=corpus/db/medium/2810.sp
M0 VOUT1 nets net16 nets NMOS W=360n L=1u
M1 net1004 net12 net16 nets NMOS W=360n L=500n
M2 net16 net1005 nets nets NMOS W=960n L=720n
M4 net1004 net1004 VDD VDD PMOS w=1e-6 L=130n
M5 net1004 net1005 nets nets NMOS W=960n L=130n
M6 net1005 net1005 nets nets NMOS W=5.76u L=130n
M7 neta net1007 nets nets NMOS W=3.84u L=130n
M8 net1004 net1004 VDD VDD PMOS W=360n l=0.5u
M100 net1005 neta VDD VDD PMOS w=1u l=0.18u
M102 neta neta VDD VDD NMOS w=4u l=2.4e-7
M11 net023 net024 net1007 nets NMOS W=960n L=250n
M12 net025 net010 net023 nets NMOS W=7.68u L=250n
M13 net024 net024 net023 nets NMOS W=1.44u L=720n
M14 net010 net010 net025 nets NMOS W=7.68u L=500n
M15 net1007 net1007 nets nets NMOS W=1.92u L=500n
M16 VB1 net025 nets nets NMOS W=480n L=360n
M17 net024 VB1 VDD VDD PMOS W=1.44u L=360n
M101 net010 VB1 VDD VDD PMOS w=0.5u l=0.24u
M103 net1007 VB1 VDD VDD PMOS w=0.8u l=0.18u
M20 VB1 VB1 neta VDD PMOS W=2.88u L=250n
M21 VIN1 VCLK1 net11 nets NMOS W=960n L=1u
M22 net11 VCLK2 net12 nets NMOS W=720n L=720n
C0 net12 VOUT1 1.5p
R100 VIN1 net1004 2e4
V100 net12 nets DC 1.2
L100 VDD net1004 1n
V101 net023 net12 DC 1.8
.end

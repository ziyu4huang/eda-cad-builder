* medium_compound_058
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr1_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=720n L=180n
M102 net2 net1 vdd! vdd! PMOS w=0.35u l=0.24u
M2 net3 net4 gnd! gnd! NMOS W=5.76u L=250n
M104 net0 net5 net3 gnd! NMOS w=8u l=0.18u
M4 net2 net6 net3 gnd! NMOS W=720n L=720n
M5 net4 net4 net6 gnd! NMOS W=1.44u L=360n
M6 net1 net7 gnd! net4 NMOS W=720n L=1u
M7 net4 net1 vdd! net6 PMOS W=5.76u L=180n
M101 net1 net1 vdd! vdd! PMOS w=1u l=2.4e-7
M103 net7 net7 gnd! gnd! NMOS w=1u l=0.35u
M100 net2 net0 gnd! gnd! NMOS w=1u l=0.35u
R100 net1 net7 1k
C100 net6 net0 3p
R101 net4 net5 10k
R102 net0 vdd! 2e4
.end

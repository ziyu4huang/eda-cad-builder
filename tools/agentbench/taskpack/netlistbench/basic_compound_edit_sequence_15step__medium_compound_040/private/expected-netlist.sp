* medium_compound_040
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr14_2_flat.sp
M100 net3 net4 net2 gnd! PMOS w=8u l=0.35u
M102 net2 net5 gnd! gnd! NMOS w=4u l=0.24u
M4 net3 net3 vdd! vdd! PMOS w=0.0000005 L=130n
M5 net5 net5 gnd! gnd! NMOS W=2.88u L=250n
M6 net6 net7 gnd! gnd! NMOS w=0.000001 L=1u
M7 net5 net9 vdd! vdd! PMOS W=720n L=130n
M9 net8 net7 gnd! gnd! NMOS W=2.88u l=2.4e-7
M101 net9 net7 gnd! gnd! PMOS w=1u l=0.18u
C100 net9 vdd! 3p
L100 net4 net9 47n
V100 net1 net8 DC 1.8
.end

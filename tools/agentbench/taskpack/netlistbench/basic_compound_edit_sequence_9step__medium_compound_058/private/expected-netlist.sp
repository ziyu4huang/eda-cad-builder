* medium_compound_058
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr1_1_flat.sp
M0 net0 net4 vdd! vdd! PMOS W=720n L=180n
M1 net5 net1 vdd! vdd! PMOS W=360n L=250n
M2 netp net4 gnd! gnd! NMOS W=5.76u L=250n
M3 net0 net5 netp gnd! NMOS W=720n L=1u
M4 net2 net6 netp gnd! NMOS W=720n L=720n
M102 net4 net4 gnd! gnd! NMOS w=0.35u l=0.35u
M101 net1 net7 gnd! gnd! NMOS w=0.35u l=2.4e-7
M100 net4 net1 vdd! vdd! NMOS w=0.35u l=0.5u
M8 net1 net1 0 vdd! PMOS W=7.68u L=500n
M9 net7 net7 gnd! gnd! NMOS w=0.000004 L=250n
V100 net5 net4 DC 1.2
.end

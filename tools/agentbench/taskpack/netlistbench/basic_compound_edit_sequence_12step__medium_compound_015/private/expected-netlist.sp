* medium_compound_015
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr14_2_flat.sp
M0 net0 net1 vdd! net9 PMOS W=1.92u L=1u
M2 netf net4 gnd! gnd! NMOS W=1.44u L=250n
M3 net0 net5 netf gnd! NMOS W=5.76u L=1u
M4 net2 net6 netf gnd! NMOS W=3.84u L=720n
M103 net4 net4 gnd! gnd! PMOS w=4u l=0.18u
M6 net1 net7 gnd! gnd! NMOS W=720n l=0.35u
M100 net4 net1 vdd! vdd! PMOS w=2e-6 l=0.24u
M101 net1 net1 vdd! vdd! PMOS w=0.8u l=0.24u
M10 net9 net7 gnd! gnd! NMOS w=4u L=180n
M102 net8 net8 vdd! vdd! NMOS w=0.35u l=0.35u
V100 net9 net7 DC 0.6
.end

* medium_compound_040
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr14_2_flat.sp
M102 net0 net1 net2 gnd! PMOS w=0.35u l=0.35u
M1 net3 net4 net2 gnd! NMOS W=3.84u L=720n
M2 net2 net5 gnd! gnd! NMOS W=1.44u l=2.4e-7
M3 net0 net2 vdd! vdd! PMOS W=7.68u L=130n
M101 net5 net5 gnd! gnd! NMOS w=0.35u l=0.18u
M6 net6 net7 gnd! net0 NMOS W=360n L=1u
M8 net6 net6 vdd! vdd! PMOS w=1u L=360n
M10 net9 net7 gnd! gnd! NMOS W=1.44u L=360n
M100 net6 net3 net6 vdd! PMOS w=4u l=2.4e-7
.end

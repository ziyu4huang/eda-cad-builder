* medium_compound_058
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr1_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=720n L=180n
M1 net2 net1 vdd! vdd! PMOS W=360n L=250n
M2 net3 net4 gnd! gnd! NMOS W=5.76u L=250n
M3 net0 net5 net3 gnd! NMOS W=720n L=1u
M4 net2 net6 net3 gnd! NMOS W=720n L=720n
M5 net4 net4 net5 gnd! NMOS W=1.44u L=360n
M7 net4 net1 vdd! vdd! PMOS W=5.76u L=180n
M100 net1 net1 vdd! vdd! NMOS w=1u l=2.4e-7
M9 net7 net7 gnd! gnd! NMOS W=5.76u L=250n
.end

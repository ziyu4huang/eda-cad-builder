* complex_compound_090
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_l1_cr2_2_flat.sp
M1 net2 netk vdd! vdd! PMOS W=480n L=720n
M2 net1 netk vdd! vdd! PMOS W=3.84u L=180n
M3 net4 net2 net6 vdd! PMOS W=480n L=130n
M5 net2 net6 ctrl_6213ff gnd! NMOS W=1.44u L=250n
M6 net1 net5 net7 gnd! NMOS W=3.84u L=180n
M8 net4 net5 gnd! gnd! NMOS W=360n L=360n
M9 netk net5 gnd! gnd! NMOS W=5.76u L=360n
M10 net5 net5 gnd! gnd! NMOS w=1e-6 L=500n
M11 netk netk vdd! vdd! PMOS W=720n L=250n
M102 net5 net9 vdd! vdd! PMOS w=0.5u l=0.24u
M13 net9 ctrl_fd6b69 net11 gnd! NMOS W=5.76u L=1u
M14 net10 net7 gnd! gnd! NMOS W=480n L=720n
M15 net9 net9 vdd! vdd! PMOS W=720n L=1u
V100 net7 net5 DC 1.2
M100 net4 gnd! net0 0 NMOS w=4u l=0.35u
M101 net11 net1 net10 vdd! PMOS w=2e-6 l=0.18u
.end

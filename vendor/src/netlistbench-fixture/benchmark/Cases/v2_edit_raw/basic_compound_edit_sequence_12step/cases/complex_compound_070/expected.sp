* complex_compound_070
* source_path=corpus/db/complex/align_fully_differential_cascode_pmos_LG_load_biasn_cr4_2_flat.sp
M0 net0 net1 netd gnd! NMOS W=3.84u L=500n
M1 net3 net1 net4 gnd! NMOS W=480n L=500n
M100 net4 net5 gnd! gnd! NMOS w=0.5u l=0.35u
M3 netd net5 gnd! gnd! NMOS W=1.44u L=360n
M4 net6 net7 vdd! net3 PMOS W=360n L=130n
M5 net3 net8 net1 net9 PMOS W=1.92u L=720n
M6 net0 net10 net6 net9 PMOS W=1.92u l=0.5u
M7 net5 net5 net11 gnd! NMOS W=3.84u L=130n
M8 net11 net11 gnd! gnd! NMOS W=2.88u L=360n
M9 net5 net1 vdd! vdd! PMOS W=480n L=720n
M10 net12 net13 net1 gnd! NMOS W=3.84u L=1u
M11 net15 net16 net12 gnd! NMOS W=960n L=360n
M12 net13 net13 net12 gnd! NMOS w=0.0000005 L=720n
M101 net16 net16 net15 gnd! NMOS w=1u l=0.24u
M14 net14 net14 gnd! gnd! NMOS W=720n L=180n
M15 net11 net15 gnd! gnd! NMOS W=3.84u L=500n
M16 net13 net11 vdd! ctrl_f19e7e PMOS W=960n L=500n
M17 net16 net11 vdd! vdd! PMOS W=720n L=1u
M18 net14 net10 vdd! vdd! PMOS W=2.88u L=720n
M19 net11 net11 vdd! vdd! PMOS W=5.76u L=720n
V100 net1 net15 DC 1.8
C100 net7 net14 100p
.end

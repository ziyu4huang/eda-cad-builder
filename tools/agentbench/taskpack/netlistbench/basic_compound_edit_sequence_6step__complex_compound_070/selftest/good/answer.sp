* complex_compound_070
* source_path=corpus/db/complex/align_fully_differential_cascode_pmos_LG_load_biasn_cr4_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=3.84u l=0.35u
M1 net3 net1 net4 gnd! NMOS W=480n L=500n
M2 net4 net5 gnd! gnd! NMOS W=1.44u L=500n
M3 net2 net5 gnd! gnd! NMOS W=1.44u L=360n
M4 net6 net7 vdd! vdd! PMOS W=360n L=130n
M5 net3 net8 net6 ctrl_5f2568 PMOS W=1.92u L=720n
M6 net0 net10 net6 net9 PMOS W=1.92u L=1u
M7 net5 net5 net11 gnd! NMOS W=3.84u L=130n
M100 net11 net11 gnd! gnd! PMOS w=1u l=0.5u
M9 net5 net1 vdd! vdd! PMOS W=480n L=720n
M10 netx net13 net14 gnd! NMOS W=3.84u L=1u
M11 net15 net16 netx gnd! NMOS W=960n L=360n
M12 net13 net13 netx gnd! NMOS W=960n L=720n
M13 net16 net16 net15 gnd! NMOS W=960n L=720n
M14 net14 net14 gnd! gnd! NMOS W=720n L=180n
M15 net11 net15 gnd! gnd! NMOS W=3.84u L=500n
M16 net13 net11 vdd! vdd! PMOS W=960n L=500n
M17 net16 net11 vdd! vdd! PMOS W=720n L=1u
M19 net11 net11 vdd! vdd! PMOS W=5.76u L=720n
M101 ctrl_5f2568 net13 gnd! 0 NMOS w=4u l=2.4e-7
.end

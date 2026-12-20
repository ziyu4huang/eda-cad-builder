* complex_compound_073
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_4_cr6_3_flat.sp
M101 net0 net1 vdd! vdd! NMOS w=0.35u l=0.18u
M2 net13 net3 vdd! vdd! PMOS W=1.44u L=130n
M4 net0 net5 gnd! gnd! NMOS W=720n L=720n
M5 net2 ctrl_8d00ad net7 gnd! NMOS W=960n L=250n
M6 net1 net8 net7 gnd! NMOS W=480n L=250n
M7 net7 net5 gnd! gnd! NMOS W=720n L=180n
M8 net4 net5 gnd! gnd! NMOS W=7.68u L=500n
M100 net5 net5 gnd! gnd! PMOS w=0.8u l=0.24u
M10 net13 net9 gnd! gnd! NMOS W=5.76u L=130n
M11 net9 net9 gnd! gnd! NMOS W=1.92u L=250n
M12 net5 net3 vdd! vdd! PMOS W=7.68u L=1u
M13 net3 net3 vdd! vdd! PMOS W=720n L=130n
M14 net9 net10 vdd! vdd! PMOS W=480n L=1u
M15 net10 ctrl_470391 net12 gnd! NMOS W=3.84u L=720n
M16 net2 net12 gnd! gnd! NMOS W=360n L=720n
M17 gnd! net13 gnd! gnd! NMOS W=480n L=250n
M18 net13 net13 gnd! gnd! NMOS w=1e-6 L=250n
M19 net10 net10 vdd! vdd! PMOS W=2.88u L=250n
M21 net13 net10 vdd! vdd! PMOS w=1u L=250n
V100 net12 net2 DC 1.8
I100 ctrl_470391 net7 DC 75u
.end

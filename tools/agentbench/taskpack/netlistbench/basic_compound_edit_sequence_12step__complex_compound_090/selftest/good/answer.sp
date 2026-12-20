* complex_compound_090
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_l1_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=960n L=1u
M2 net1 net3 vdd! vdd! PMOS W=3.84u L=180n
M101 net4 net2 vdd! vdd! NMOS w=0.5u l=0.24u
M5 net2 net6 net7 gnd! NMOS w=1u L=250n
M6 net1 net8 net7 ctrl_e0f1e8 NMOS W=3.84u L=180n
M7 net7 net5 gnd! gnd! NMOS W=720n L=500n
M8 net4 net5 gnd! gnd! NMOS W=360n L=360n
M102 net3 net5 gnd! gnd! NMOS w=0.8u l=0.18u
M10 net5 net5 gnd! gnd! NMOS W=720n L=500n
M11 net3 net3 vdd! vdd! PMOS W=720n L=250n
M100 net5 net9 vdd! vdd! PMOS w=2e-6 l=0.5u
M13 net9 net3 net11 gnd! NMOS W=5.76u L=1u
M14 net10 net11 gnd! gnd! NMOS W=480n L=720n
M15 net9 net9 vdd! vdd! PMOS W=720n L=1u
M16 net10 net9 vdd! vdd! PMOS W=2.88u L=500n
V100 net1 net5 DC 1.2
C100 net10 net8 2e-12
L100 net8 net0 47n
V101 net6 net5 DC 0.6
.end

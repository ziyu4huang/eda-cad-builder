* complex_compound_082
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_cr16_1_flat.sp
M0 netf net1 vdd! vdd! PMOS W=5.76u L=180n
M1 net9 net3 vdd! vdd! PMOS W=720n L=1u
M2 net1 gnd! vdd! vdd! PMOS W=720n L=180n
M3 netv net2 vdd! vdd! PMOS W=480n L=130n
M4 netf net5 gnd! gnd! NMOS W=5.76u L=250n
M5 net2 net6 net7 gnd! NMOS w=0.000001 L=720n
M100 net7 net5 gnd! gnd! PMOS w=1u l=0.35u
M8 netv net5 gnd! gnd! NMOS W=960n L=180n
M9 net5 net5 gnd! gnd! NMOS W=2.88u l=0.00000018
M10 net3 net9 gnd! gnd! NMOS W=960n l=5e-7
M11 net9 net9 gnd! gnd! NMOS w=1u L=500n
M101 net5 net3 vdd! vdd! PMOS w=2e-6 l=0.24u
M102 net10 net10 net11 vdd! NMOS w=0.35u l=2.4e-7
C100 vdd! 0 0.4p
.end

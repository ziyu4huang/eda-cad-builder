* complex_compound_073
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_4_cr6_3_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=5.76u L=250n
M102 net2 net3 vdd! vdd! NMOS w=2e-6 l=0.24u
M2 net1 net3 vdd! vdd! PMOS W=1.44u L=130n
M3 net4 net2 vdd! vdd! PMOS W=3.84u L=360n
M100 net0 net5 gnd! gnd! PMOS w=1u l=0.24u
M5 net2 net6 net7 gnd! NMOS W=960n L=250n
M6 net1 net7 net7 gnd! NMOS W=480n L=250n
M7 net7 net5 gnd! gnd! NMOS W=720n L=180n
M8 net4 net5 gnd! gnd! NMOS W=7.68u L=500n
M9 net5 net5 gnd! gnd! NMOS W=360n L=130n
M10 net3 net9 gnd! gnd! NMOS W=5.76u L=130n
M12 net5 net4 vdd! vdd! PMOS W=7.68u L=1u
M13 net3 net3 vdd! net12 PMOS W=720n L=130n
M14 net9 net10 ctrl_639cb7 vdd! PMOS W=480n L=1u
M15 net9 net11 net12 gnd! NMOS W=3.84u L=720n
M16 net11 net12 gnd! gnd! NMOS W=360n L=720n
M17 net12 net13 gnd! gnd! NMOS W=480n L=250n
M18 net13 net13 gnd! gnd! NMOS W=2.88u L=250n
M19 net10 net10 vdd! vdd! PMOS W=2.88u L=250n
M20 net11 net10 vdd! vdd! PMOS W=960n L=720n
M21 net13 net10 vdd! vdd! PMOS W=960n L=250n
I100 net8 net9 DC 75u
V100 net12 net5 DC 1.2
C100 vdd! net4 100p
M101 net10 net5 net12 0 NMOS w=2e-6 l=0.18u
.end

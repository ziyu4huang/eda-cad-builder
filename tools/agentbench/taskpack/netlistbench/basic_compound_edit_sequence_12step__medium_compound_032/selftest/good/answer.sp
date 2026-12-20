* medium_compound_032
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 gnd! net2 NMOS W=7.68u L=720n
M1 net1 net2 gnd! gnd! NMOS W=480n L=720n
M2 net2 net2 gnd! gnd! NMOS W=5.76u L=500n
M3 net0 net5 vdd! vdd! PMOS W=7.68u L=500n
M102 net4 net3 vdd! vdd! NMOS w=1u l=0.18u
M101 net1 net5 net4 net6 NMOS w=0.35u l=0.18u
M100 net2 net7 net4 net6 NMOS w=0.5u l=0.35u
M9 net9 net9 gnd! gnd! NMOS W=3.84u L=500n
M10 net8 net3 vdd! vdd! PMOS W=5.76u L=720n
M11 net3 net3 vdd! vdd! PMOS W=5.76u l=0.00000024
M13 net10 net11 gnd! gnd! NMOS W=2.88u L=250n
M15 net10 net10 vdd! vdd! PMOS W=7.68u L=250n
M16 net11 net10 vdd! vdd! PMOS w=0.0000005 L=250n
I100 net10 net11 DC 35u
.end

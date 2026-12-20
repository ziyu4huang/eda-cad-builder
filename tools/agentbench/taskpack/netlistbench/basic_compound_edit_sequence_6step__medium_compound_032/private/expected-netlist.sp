* medium_compound_032
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=7.68u L=720n
M1 net1 net2 gnd! ctrl_4ce8e7 NMOS W=480n L=720n
M2 net2 net2 gnd! gnd! NMOS W=5.76u L=500n
M3 net0 net3 vdd! vdd! PMOS W=7.68u L=500n
M4 net4 net3 vdd! vdd! PMOS W=5.76u L=180n
M5 net1 net5 net4 net6 PMOS W=1.44u L=250n
M6 net2 net7 net4 net6 PMOS W=1.92u L=250n
M7 netj netj gnd! gnd! NMOS W=360n L=180n
M8 net3 net9 gnd! gnd! NMOS W=3.84u L=250n
M9 net9 net9 gnd! gnd! NMOS W=3.84u L=500n
M10 netj net3 vdd! vdd! PMOS W=5.76u L=720n
M100 net3 net3 vdd! vdd! PMOS w=8u l=0.5u
M13 net10 net11 gnd! gnd! NMOS W=2.88u L=250n
M14 net11 net11 gnd! gnd! NMOS W=3.84u l=1.8e-7
M15 net10 net10 vdd! vdd! PMOS W=7.68u L=250n
M16 net11 net10 vdd! vdd! PMOS W=2.88u L=250n
I100 net3 net2 DC 5e-5
.end

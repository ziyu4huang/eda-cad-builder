* medium_compound_058
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr1_1_flat.sp
M0 netb net1 vdd! vdd! PMOS W=720n L=180n
M1 net2 net1 vdd! vdd! PMOS W=360n l=5e-7
M3 netb net5 net3 gnd! NMOS W=720n L=1u
M4 net2 net6 net3 gnd! NMOS W=720n L=720n
M5 net4 net4 gnd! gnd! NMOS W=1.44u L=360n
M101 net1 net7 gnd! gnd! PMOS w=4u l=2.4e-7
M7 net4 net1 vdd! vdd! PMOS W=5.76u L=180n
M8 net1 net1 vdd! vdd! PMOS W=7.68u L=500n
M9 net7 net7 gnd! ctrl_25657c NMOS W=5.76u L=250n
M100 net1 net5 net3 0 NMOS w=4u l=0.18u
.end

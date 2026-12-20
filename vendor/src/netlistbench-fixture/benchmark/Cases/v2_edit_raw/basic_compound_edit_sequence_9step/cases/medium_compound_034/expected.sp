* medium_compound_034
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 vdd! net7 PMOS W=480n L=500n
M1 net1 net1 vdd! vdd! PMOS W=720n L=1u
M2 net2 net3 net4 net5 PMOS W=360n L=720n
M3 net6 net7 net4 net5 PMOS w=0.0000005 L=180n
M4 net4 net8 vdd! vdd! PMOS W=480n L=180n
M5 net0 net2 gnd! gnd! NMOS W=1.44u L=720n
M6 net1 net6 gnd! gnd! NMOS W=720n L=1u
M100 net6 net6 gnd! gnd! PMOS w=0.5u l=0.18u
M9 net9 net9 gnd! gnd! NMOS W=3.84u L=500n
M10 net8 net10 gnd! gnd! NMOS W=1.92u L=500n
M11 net10 net10 gnd! gnd! NMOS W=480n L=360n
M12 net9 net8 vdd! vdd! PMOS W=720n L=180n
M13 net8 net8 vdd! vdd! PMOS W=720n L=720n
M14 net10 net1 vdd! vdd! PMOS W=960n L=360n
M15 net11 netd gnd! gnd! NMOS W=2.88u L=720n
M16 netd netd gnd! gnd! NMOS W=7.68u L=360n
M17 net11 net11 vdd! vdd! PMOS W=480n L=360n
M18 netd net11 vdd! vdd! PMOS W=3.84u L=720n
L100 net9 0 100n
L101 net6 vdd! 47n
L102 net4 net8 1n
.end

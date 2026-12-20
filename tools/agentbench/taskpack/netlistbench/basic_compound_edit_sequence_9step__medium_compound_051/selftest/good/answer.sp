* medium_compound_051
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pnmos_4_cr14_2_flat.sp
M0 nety net1 net2 net3 PMOS W=1.44u L=360n
M1 net4 net5 net2 net3 PMOS W=2.88u L=720n
M2 net2 net6 vdd! vdd! PMOS W=480n L=360n
M3 nety net7 gnd! gnd! NMOS W=480n L=720n
M4 net4 net7 ctrl_42d480 gnd! NMOS W=1.44u L=180n
M5 net7 net7 gnd! gnd! NMOS W=1.92u L=360n
M6 net6 net8 gnd! gnd! NMOS W=7.68u L=180n
M7 net8 net8 gnd! gnd! NMOS W=1.44u l=0.00000035
M8 net7 net6 vdd! ctrl_1ac8d8 PMOS W=2.88u L=500n
M100 net6 net6 vdd! vdd! PMOS w=1u l=0.35u
M10 net8 net9 vdd! vdd! PMOS W=960n L=130n
M11 net9 net10 gnd! gnd! NMOS W=480n L=500n
M13 net9 net9 vdd! vdd! PMOS W=5.76u L=250n
V100 net8 net11 DC 0.9
I100 net4 net8 DC 20u
.end

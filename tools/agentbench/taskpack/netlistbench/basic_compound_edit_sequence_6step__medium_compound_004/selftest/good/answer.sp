* medium_compound_004
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr14_2_flat.sp
M0 nete net1 vdd! vdd! PMOS W=720n L=500n
M1 net2 net1 vdd! vdd! PMOS W=360n L=720n
M2 net3 net4 gnd! gnd! NMOS W=2.88u L=500n
M3 nete net5 net3 gnd! NMOS W=480n L=180n
M4 net2 net6 net3 gnd! NMOS W=7.68u L=130n
M5 net4 net4 gnd! gnd! NMOS W=5.76u l=0.00000018
M6 ctrl_418ed5 net7 gnd! gnd! NMOS W=480n L=250n
M7 net7 net7 gnd! gnd! NMOS W=1.92u L=500n
M8 net4 net1 vdd! vdd! PMOS W=360n L=130n
M9 net1 net1 vdd! vdd! PMOS W=3.84u L=360n
M10 net7 net8 vdd! vdd! PMOS W=360n L=180n
M100 net10 net9 gnd! gnd! PMOS w=4u l=0.18u
M13 net8 net8 vdd! vdd! PMOS W=3.84u L=720n
M14 net9 net8 vdd! vdd! PMOS W=480n L=500n
V100 net10 nete DC 0.9
.end

* medium_compound_066
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr4_2_flat.sp
M0 netw net1 net2 gnd! NMOS W=2.88u L=500n
M1 net3 net4 net2 gnd! NMOS W=720n L=250n
M2 net2 net5 gnd! gnd! NMOS W=360n L=1u
M3 netw net3 vdd! vdd! PMOS W=480n L=360n
M4 net3 net3 vdd! vdd! PMOS W=1.92u L=360n
M5 net5 net5 gnd! gnd! NMOS W=480n L=720n
M6 net6 net7 gnd! gnd! NMOS W=960n L=500n
M7 net5 net6 vdd! vdd! PMOS W=360n L=250n
M8 net6 net6 vdd! vdd! PMOS W=1.44u L=1u
M9 net8 net9 net7 gnd! NMOS W=960n L=720n
M10 net10 net11 net8 gnd! NMOS w=4u L=720n
M11 net9 net9 net8 gnd! NMOS W=2.88u L=130n
M12 net11 net11 net10 ctrl_6d0ad9 NMOS W=3.84u L=180n
M13 net7 net7 gnd! gnd! NMOS W=2.88u L=250n
M14 net12 net10 gnd! gnd! NMOS W=720n L=1u
M15 net9 net12 vdd! vdd! PMOS W=960n L=360n
M16 net11 net12 vdd! vdd! PMOS W=480n L=130n
M17 net7 net12 vdd! vdd! PMOS W=1.44u L=500n
M18 net12 net12 vdd! vdd! PMOS w=4e-6 L=720n
V100 gnd! net5 DC 1.2
L100 net11 0 10n
R100 net8 ctrl_6d0ad9 1k
C100 net9 net4 0.4p
V101 net7 netw DC 1.2
.end

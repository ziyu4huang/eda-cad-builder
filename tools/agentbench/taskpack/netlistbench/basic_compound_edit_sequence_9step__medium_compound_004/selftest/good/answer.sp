* medium_compound_004
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr14_2_flat.sp
M102 net0 net1 vdd! vdd! NMOS w=0.8u l=0.35u
M1 net2 net1 vdd! vdd! PMOS W=360n L=720n
M101 net3 net4 gnd! gnd! PMOS w=8u l=0.35u
M3 net0 net5 net3 gnd! NMOS W=480n L=180n
M5 net4 net4 gnd! gnd! NMOS W=5.76u L=130n
M6 net2 net7 gnd! gnd! NMOS W=480n L=250n
M100 net7 net7 gnd! gnd! NMOS w=4u l=0.24u
M8 net4 net1 vdd! vdd! PMOS W=360n L=130n
M9 net1 net1 vdd! vdd! PMOS W=3.84u L=360n
M10 net7 net8 vdd! net1 PMOS W=360n L=180n
M11 net8 net9 gnd! gnd! NMOS W=1.44u L=130n
M12 net10 net9 gnd! gnd! NMOS W=5.76u L=500n
M13 net8 net8 vdd! vdd! PMOS W=3.84u L=720n
M14 net9 net8 vdd! vdd! PMOS W=480n L=500n
V100 net7 net10 DC 1.2
I100 net6 net10 DC 75u
V101 net3 net2 DC 1.2
.end

* medium_compound_043
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr2_2_flat.sp
M100 net2 net1 vdd! vdd! PMOS w=8u l=2.4e-7
M101 net3 net4 gnd! gnd! PMOS w=4u l=2.4e-7
M4 net2 net6 net3 net6 NMOS W=720n L=130n
M5 net4 net4 gnd! gnd! NMOS w=1e-6 L=180n
M6 net4 net7 vdd! ctrl_00dccb PMOS W=480n L=500n
M9 net7 ctrl_89986c vdd! vdd! PMOS W=7.68u L=500n
M10 net8 net7 vdd! ctrl_eabe7d PMOS W=360n L=180n
R100 vdd! net0 1k
R101 net5 net4 17
L100 ctrl_00dccb net6 1n
V100 net2 net0 DC 1.8
.end

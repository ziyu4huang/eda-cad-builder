* medium_compound_043
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr2_2_flat.sp
M0 net0 netp vdd! vdd! PMOS W=1.44u L=180n
M1 net2 netp vdd! vdd! PMOS W=1.92u L=360n
M2 net3 net4 gnd! gnd! NMOS W=960n L=720n
M4 net2 net6 net3 net2 NMOS W=720n L=130n
M100 net4 net4 gnd! gnd! PMOS w=0.8u l=0.5u
M6 net4 net7 vdd! vdd! PMOS W=480n L=500n
M7 net7 net8 net9 gnd! NMOS W=720n L=360n
M8 net8 net9 gnd! gnd! NMOS W=7.68u L=180n
M9 net7 net7 vdd! vdd! PMOS W=7.68u l=0.35u
M10 net8 net7 vdd! vdd! PMOS W=360n L=180n
I100 net2 net5 DC 75u
.end

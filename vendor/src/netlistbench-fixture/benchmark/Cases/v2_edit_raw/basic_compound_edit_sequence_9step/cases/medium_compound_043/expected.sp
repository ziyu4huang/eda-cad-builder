* medium_compound_043
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr2_2_flat.sp
M0 netj net1 vdd! vdd! PMOS W=1.44u L=180n
M2 net3 net4 net0 gnd! NMOS W=960n L=720n
M3 net0 net5 net3 gnd! NMOS W=7.68u L=1u
M100 net2 net6 net3 gnd! PMOS w=1u l=0.24u
M5 net4 net4 gnd! vdd! NMOS W=360n L=180n
M6 net4 netj vdd! vdd! PMOS W=480n L=500n
M7 netj net8 net9 gnd! NMOS W=720n L=360n
M10 net8 netj vdd! vdd! PMOS W=360n L=180n
R100 gnd! vdd! 1k
.end

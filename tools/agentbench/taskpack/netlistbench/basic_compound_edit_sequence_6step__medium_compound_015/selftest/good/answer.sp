* medium_compound_015
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr14_2_flat.sp
M100 net0 net1 vdd! vdd! PMOS w=8u l=0.35u
M1 netj net1 vdd! vdd! PMOS W=720n L=500n
M2 net3 net4 gnd! gnd! NMOS W=1.44u L=250n
M3 net0 net5 net3 gnd! NMOS W=5.76u L=1u
M4 netj net6 net3 gnd! NMOS W=3.84u L=720n
M5 net4 net4 gnd! gnd! NMOS W=1.44u L=180n
M6 net1 net5 gnd! gnd! NMOS W=720n L=130n
M7 net4 net1 vdd! vdd! PMOS W=480n L=500n
M8 net1 net1 vdd! vdd! PMOS W=7.68u l=0.00000018
M9 net8 net7 gnd! gnd! NMOS W=360n L=500n
M10 net9 net7 gnd! gnd! NMOS W=720n L=180n
M12 net7 net8 vdd! vdd! PMOS W=960n L=360n
V100 vdd! 0 DC 1.2
.end

* medium_compound_050
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_l1_cr3_2_flat.sp
M0 net0 net1 net2 net3 PMOS W=960n L=1u
M2 net2 net6 vdd! vdd! PMOS W=480n L=180n
M3 net0 net7 gnd! gnd! NMOS W=3.84u L=180n
M100 net4 net7 gnd! gnd! PMOS w=0.5u l=0.5u
M5 net7 net7 gnd! gnd! NMOS W=5.76u L=360n
M6 net6 net8 gnd! gnd! NMOS W=960n L=1u
M7 net7 net6 vdd! vdd! PMOS W=360n L=1u
M8 net6 net6 vdd! vdd! PMOS W=2.88u L=180n
M9 netg netg vdd! vdd! PMOS W=480n L=250n
M10 net8 netg vdd! vdd! PMOS W=1.44u L=360n
M11 net8 net8 gnd! gnd! NMOS W=1.44u L=250n
M12 netg net8 net10 gnd! NMOS W=360n L=500n
.end

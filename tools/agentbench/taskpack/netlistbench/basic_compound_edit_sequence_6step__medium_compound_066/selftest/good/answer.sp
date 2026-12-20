* medium_compound_066
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr4_2_flat.sp
M0 net0 net1 net2 vdd! NMOS W=2.88u L=500n
M1 net3 net4 net2 gnd! NMOS W=720n L=250n
M2 net2 net5 gnd! gnd! NMOS W=360n L=1u
M3 net0 net3 vdd! vdd! PMOS W=480n L=360n
M5 net5 net5 gnd! gnd! NMOS W=480n L=720n
M6 net6 net7 gnd! gnd! NMOS W=960n L=500n
M7 net5 net6 vdd! vdd! PMOS W=360n L=250n
M8 net6 net6 vdd! vdd! PMOS W=1.44u l=0.0000005
M9 net8 net9 net7 gnd! NMOS W=960n L=720n
M10 net10 net11 net8 gnd! NMOS W=7.68u L=720n
M101 net9 net9 net8 gnd! NMOS w=0.5u l=2.4e-7
M12 net11 net11 net10 gnd! NMOS W=3.84u L=180n
M13 net7 net7 gnd! gnd! NMOS W=2.88u L=250n
M14 netm net10 gnd! gnd! NMOS W=720n L=1u
M15 net9 netm vdd! vdd! PMOS W=960n L=360n
M16 net11 netm vdd! vdd! PMOS W=480n L=130n
M17 net7 netm vdd! vdd! PMOS W=1.44u L=500n
M18 netm netm vdd! vdd! PMOS W=480n L=720n
M100 gnd! net7 net11 0 NMOS w=4u l=0.35u
.end

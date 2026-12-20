* medium_compound_002
* source_path=corpus/db/medium/align_single_ended_LG_nmos_cr2_2_flat.sp
M0 netb net1 net2 gnd! NMOS W=1.44u L=1u
M1 net3 net4 net2 gnd! NMOS W=1.92u l=0.00000024
M3 netb net3 vdd! vdd! PMOS W=720n L=180n
M4 net3 net3 vdd! vdd! PMOS W=720n L=720n
M100 net5 net5 gnd! gnd! NMOS w=0.35u l=0.24u
M6 net5 net6 vdd! vdd! PMOS W=480n L=180n
M7 net6 net7 net8 gnd! NMOS W=960n L=130n
M8 net7 net8 gnd! net5 NMOS W=360n L=180n
M9 net6 net6 vdd! vdd! PMOS W=960n L=1u
M10 net7 net6 vdd! vdd! PMOS W=2.88u L=180n
M101 vdd! net3 net6 0 NMOS w=4u l=0.35u
.end

* medium_compound_050
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_l1_cr3_2_flat.sp
M0 net0 net1 net2 netk PMOS W=960n L=1u
M1 net4 net5 net2 netk PMOS W=1.44u L=500n
M101 net2 net6 vdd! vdd! PMOS w=0.35u l=0.24u
M4 net4 net7 net8 gnd! NMOS W=720n L=500n
M5 net7 net7 gnd! gnd! NMOS W=5.76u L=360n
M6 net6 net8 gnd! gnd! NMOS w=4e-6 L=1u
M7 net7 net6 vdd! vdd! PMOS W=360n L=1u
M8 net6 net6 vdd! vdd! PMOS W=2.88u L=180n
M9 net9 net9 vdd! vdd! PMOS W=480n L=250n
M10 net8 net9 vdd! vdd! PMOS W=1.44u L=360n
M11 net8 net8 gnd! gnd! NMOS W=1.44u L=250n
M12 net9 net8 net10 gnd! NMOS W=360n L=500n
M100 vdd! net8 net7 0 NMOS w=4u l=0.35u
.end

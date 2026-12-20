* medium_compound_050
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_l1_cr3_2_flat.sp
M1 net4 net5 net2 net3 PMOS W=1.44u L=500n
M104 net2 net6 vdd! vdd! NMOS w=8u l=2.4e-7
M100 net0 net7 gnd! gnd! NMOS w=0.8u l=0.5u
M4 net4 net7 gnd! net8 NMOS W=720n L=500n
M5 net7 net7 gnd! gnd! NMOS w=0.0000005 L=360n
M6 net9 net8 gnd! gnd! NMOS W=960n L=1u
M7 net7 net6 vdd! vdd! PMOS W=360n l=1.8e-7
M101 net6 net6 vdd! vdd! NMOS w=8u l=0.24u
M9 net9 net2 vdd! vdd! PMOS W=480n L=250n
M103 net8 net9 vdd! vdd! PMOS w=1u l=0.35u
M11 net8 net8 gnd! gnd! NMOS w=2u L=250n
M105 net9 net8 net10 gnd! NMOS w=0.8u l=0.35u
M102 net10 vdd! net7 vdd! PMOS w=0.5u l=2.4e-7
R100 net9 net6 17
V100 net2 net10 DC 0.6
.end

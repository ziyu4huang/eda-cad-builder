* medium_compound_002
* source_path=corpus/db/medium/align_single_ended_LG_nmos_cr2_2_flat.sp
M101 net0 net1 net2 gnd! NMOS w=0.5u l=0.18u
M105 net3 net4 net2 gnd! PMOS w=4u l=2.4e-7
M2 net2 net5 gnd! gnd! NMOS w=2u L=1u
M4 net3 net3 vdd! vdd! PMOS w=0.000001 L=720n
M5 net5 net5 gnd! net4 NMOS W=480n L=130n
M6 net5 net6 vdd! vdd! PMOS W=480n l=0.00000024
M104 net6 net7 net8 gnd! PMOS w=2e-6 l=0.24u
M8 net7 net8 gnd! gnd! NMOS w=0.000004 L=180n
M9 net6 net7 vdd! vdd! PMOS W=960n L=1u
M100 net7 net6 vdd! vdd! PMOS w=0.8u l=0.24u
V100 net1 net3 DC 1.8
L100 net0 gnd! 47n
M102 net7 net4 net2 gnd! NMOS w=2e-6 l=0.18u
M103 net8 net3 vdd! gnd! NMOS w=1u l=0.35u
.end

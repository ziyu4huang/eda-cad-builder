* medium_compound_064
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr2_2_flat.sp
M1 net1 net1 vdd! vdd! PMOS W=360n l=0.00000035
M101 net6 net7 net4 net5 NMOS w=8u l=2.4e-7
M4 net4 net8 vdd! vdd! PMOS W=360n L=180n
M5 net0 netb gnd! gnd! NMOS W=720n L=360n
M6 net1 net6 gnd! gnd! NMOS W=5.76u L=360n
M7 netb netb gnd! gnd! NMOS W=5.76u L=500n
M100 net6 net6 gnd! gnd! PMOS w=0.5u l=2.4e-7
M9 net8 net9 gnd! net7 NMOS W=720n L=500n
M10 net8 net11 vdd! vdd! PMOS W=960n L=180n
M11 net10 net11 net9 gnd! NMOS w=0.000004 L=360n
M104 net11 net9 gnd! gnd! NMOS w=0.35u l=0.24u
M102 net10 net10 vdd! vdd! NMOS w=0.8u l=0.24u
M14 net11 ctrl_cfcc8c vdd! vdd! PMOS W=2.88u L=500n
C100 net11 net4 2e-12
V100 net8 0 DC 1.2
M103 net7 net0 gnd! 0 NMOS w=1u l=0.35u
.end

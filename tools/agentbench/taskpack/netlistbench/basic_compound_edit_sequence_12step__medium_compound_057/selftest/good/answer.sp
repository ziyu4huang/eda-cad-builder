* medium_compound_057
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_pnmos_4_cr15_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=7.68u L=500n
M1 net2 net1 vdd! vdd! PMOS W=480n L=1u
M102 net3 net2 vdd! vdd! PMOS w=4u l=0.18u
M3 net4 net0 vdd! vdd! PMOS W=960n L=500n
M4 net3 net3 gnd! gnd! NMOS W=1.44u L=500n
M5 net0 net5 net6 gnd! NMOS W=3.84u L=500n
M6 net2 net7 net6 gnd! NMOS W=960n L=500n
M7 net6 net8 gnd! gnd! NMOS W=720n l=5e-7
M9 net8 ctrl_aac285 gnd! gnd! NMOS W=1.92u L=130n
M10 net9 net10 gnd! net8 NMOS W=1.44u L=130n
M11 net10 net10 gnd! gnd! NMOS W=1.92u L=130n
M101 net8 net9 vdd! vdd! PMOS w=8u l=0.18u
M13 net9 net1 vdd! vdd! PMOS W=3.84u L=180n
M15 net11 net11 ctrl_4a03d8 vdd! PMOS W=480n L=720n
M100 vdd! gnd! net11 vdd! PMOS w=0.5u l=0.35u
C100 net11 vdd! 2e-12
M103 net1 ctrl_aac285 ctrl_4a03d8 0 NMOS w=4u l=2.4e-7
.end

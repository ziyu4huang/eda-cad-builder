* medium_compound_008
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_l1_cr14_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=960n L=130n
M1 net1 net1 vdd! vdd! PMOS W=720n L=250n
M2 net2 net3 net4 net5 PMOS W=5.76u L=360n
M3 net6 net7 net4 net5 PMOS w=4e-6 L=1u
M4 net4 net8 vdd! vdd! PMOS w=0.000002 L=500n
M5 net0 ctrl_780979 gnd! gnd! NMOS W=960n L=720n
M6 net1 net6 gnd! gnd! NMOS W=480n L=1u
M7 net2 net2 gnd! gnd! NMOS W=7.68u l=0.00000024
M8 net6 net6 gnd! ctrl_a2a059 NMOS W=5.76u L=500n
M9 net8 net9 gnd! gnd! NMOS W=5.76u L=250n
M10 net9 net9 gnd! gnd! NMOS W=5.76u L=720n
M11 net8 net8 vdd! vdd! PMOS W=360n l=0.18u
M12 net9 net10 vdd! vdd! PMOS W=7.68u l=0.0000005
M13 net10 netc gnd! gnd! NMOS W=720n L=720n
M14 net12 netc gnd! gnd! NMOS W=960n L=250n
M16 netc net10 vdd! vdd! PMOS W=1.92u L=180n
R100 net9 net10 17
M100 net9 net12 net7 0 NMOS w=0.5u l=0.18u
C100 net4 net2 3p
V100 net0 vdd! DC 0.6
V101 net9 gnd! DC 0.9
V102 ctrl_780979 net2 DC 0.9
.end

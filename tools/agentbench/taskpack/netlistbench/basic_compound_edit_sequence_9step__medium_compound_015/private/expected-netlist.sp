* medium_compound_015
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr14_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.92u L=1u
M2 net3 net4 gnd! gnd! NMOS W=1.44u L=250n
M3 net0 net5 net3 net7 NMOS W=5.76u L=1u
M101 net2 net6 net3 gnd! PMOS w=2e-6 l=0.35u
M5 net4 net4 gnd! gnd! NMOS W=1.44u L=180n
M6 net1 net7 gnd! gnd! NMOS W=720n L=130n
M7 net4 ctrl_bd3789 vdd! vdd! PMOS W=480n L=500n
M100 net1 net1 vdd! vdd! PMOS w=1u l=0.24u
M9 net8 net7 gnd! gnd! NMOS W=360n L=500n
M10 net9 net7 gnd! gnd! NMOS W=720n L=180n
M11 net8 net8 vdd! vdd! PMOS W=5.76u L=720n
M12 net7 net8 vdd! vdd! PMOS W=960n L=360n
I100 gnd! vdd! DC 20u
R100 net6 net0 2e4
L100 net1 gnd! 1n
R101 net4 net6 1k
.end

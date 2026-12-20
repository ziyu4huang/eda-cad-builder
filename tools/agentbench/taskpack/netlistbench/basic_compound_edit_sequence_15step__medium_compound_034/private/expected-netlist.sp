* medium_compound_034
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_4_cr13_1_flat.sp
M0 ctrl_2d85fb net1 vdd! vdd! PMOS W=480n L=500n
M100 net2 net3 net4 net5 PMOS w=8u l=0.18u
M102 net6 net7 net4 net5 PMOS w=1u l=0.18u
M4 net4 net8 vdd! gnd! PMOS W=480n L=180n
M5 net0 net2 gnd! gnd! NMOS w=0.000002 L=720n
M6 net1 net6 gnd! gnd! NMOS W=720n l=0.24u
M7 ctrl_828e9a net2 gnd! gnd! NMOS W=1.92u L=1u
M8 net6 net6 gnd! gnd! NMOS W=1.44u L=500n
M9 net9 net9 gnd! gnd! NMOS W=3.84u L=500n
M10 net8 net10 gnd! gnd! NMOS W=1.92u L=500n
M11 net10 net10 gnd! gnd! NMOS W=480n L=360n
M12 net9 net8 vdd! vdd! PMOS W=720n L=180n
M13 net8 net8 vdd! vdd! PMOS W=720n L=720n
M14 net10 net11 vdd! vdd! PMOS W=960n L=360n
M101 net11 net12 gnd! gnd! PMOS w=0.8u l=0.24u
M16 net12 net12 gnd! gnd! NMOS W=7.68u l=0.00000018
M103 net11 net11 vdd! vdd! PMOS w=0.5u l=0.35u
I100 net2 net7 DC 35u
R100 net1 net7 10k
L100 net10 net4 1n
.end

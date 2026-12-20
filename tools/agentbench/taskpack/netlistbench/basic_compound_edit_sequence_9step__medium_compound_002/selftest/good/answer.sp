* medium_compound_002
* source_path=corpus/db/medium/align_single_ended_LG_nmos_cr2_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.44u L=1u
M1 net3 ctrl_c08e9f net2 gnd! NMOS W=1.92u L=180n
M2 net2 nett gnd! gnd! NMOS W=480n L=1u
M3 net0 net3 vdd! vdd! PMOS W=720n L=180n
M4 net3 net3 vdd! vdd! PMOS W=720n L=720n
M5 nett nett gnd! gnd! NMOS W=480n L=130n
M100 net6 net7 net8 gnd! NMOS w=2e-6 l=0.35u
M101 net7 net8 gnd! gnd! PMOS w=0.35u l=0.24u
M9 net6 net6 vdd! vdd! PMOS W=960n L=1u
V100 net8 net1 DC 1.2
C100 net8 net7 2e-12
L100 net2 vdd! 47n
.end

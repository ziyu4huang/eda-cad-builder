* medium_compound_027
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_l1_cr4_2_flat.sp
M0 net0 net9 gnd! gnd! NMOS W=1.92u L=500n
M102 net1 net1 gnd! gnd! PMOS w=2e-6 l=0.24u
M2 net0 net2 net3 netg PMOS W=960n L=250n
M3 net1 net5 net3 netg PMOS W=1.44u L=180n
M101 net3 net6 vdd! vdd! PMOS w=1u l=0.35u
M5 net6 net7 gnd! gnd! NMOS W=5.76u L=720n
M6 net7 net7 gnd! gnd! NMOS W=5.76u L=180n
M7 net6 net6 vdd! vdd! PMOS W=7.68u L=250n
M8 net7 net8 vdd! vdd! PMOS W=960n L=500n
M9 net9 net10 net11 gnd! NMOS W=5.76u L=180n
M10 net12 net13 net9 gnd! NMOS W=480n L=360n
M11 net10 net10 net9 gnd! NMOS W=5.76u L=250n
M13 net11 net11 gnd! gnd! NMOS W=2.88u L=500n
M14 net8 net12 gnd! gnd! NMOS W=1.92u L=500n
M15 net10 net8 vdd! vdd! PMOS W=7.68u L=1u
M16 net13 net8 vdd! vdd! PMOS W=1.44u L=1u
M17 net11 net8 vdd! net2 PMOS W=720n L=130n
M18 net8 net8 vdd! vdd! PMOS W=5.76u L=360n
M100 net6 net3 net10 vdd! PMOS w=4u l=2.4e-7
I100 net3 gnd! DC 20u
V100 netg net6 DC 1.2
.end

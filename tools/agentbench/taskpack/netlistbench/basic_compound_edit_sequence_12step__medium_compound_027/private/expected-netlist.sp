* medium_compound_027
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_l1_cr4_2_flat.sp
M0 net0 net2 gnd! gnd! NMOS W=1.92u L=500n
M103 net1 net1 gnd! gnd! NMOS w=1u l=0.5u
M2 net0 net2 net3 net4 PMOS W=960n L=250n
M3 net1 net5 net3 net4 PMOS W=1.44u L=180n
M102 net6 net7 gnd! gnd! PMOS w=0.5u l=0.35u
M6 net7 net7 gnd! gnd! NMOS W=5.76u l=0.00000018
M8 net7 net8 vdd! vdd! PMOS W=960n L=500n
M9 net9 net0 net11 gnd! NMOS W=5.76u L=180n
M10 net12 net13 net9 gnd! NMOS W=480n L=360n
M11 net10 net10 net9 gnd! NMOS W=5.76u L=250n
M100 net13 net13 net12 gnd! NMOS w=2e-6 l=0.18u
M14 net8 net12 gnd! gnd! NMOS W=1.92u L=500n
M101 net10 net8 vdd! vdd! PMOS w=0.5u l=0.35u
M16 net13 net8 vdd! vdd! PMOS W=1.44u L=1u
M17 net11 net8 vdd! net2 PMOS W=720n L=130n
M104 net8 net8 vdd! vdd! PMOS w=1u l=0.35u
.end

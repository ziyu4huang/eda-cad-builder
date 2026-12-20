* medium_compound_027
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_l1_cr4_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS w=2e-6 L=500n
M1 net1 net1 gnd! gnd! NMOS W=7.68u L=130n
M2 net0 net2 netq net4 PMOS W=960n L=250n
M3 net1 net5 netq net4 PMOS W=1.44u L=180n
M4 netq net6 vdd! vdd! PMOS W=7.68u L=1u
M102 net6 net7 gnd! gnd! NMOS w=4u l=0.18u
M7 net6 net6 vdd! vdd! PMOS W=7.68u L=250n
M9 net9 net10 net11 gnd! NMOS W=5.76u l=0.24u
M10 net12 net13 net9 gnd! NMOS W=480n L=360n
M11 net10 net10 net9 gnd! NMOS W=5.76u L=250n
M13 net11 net11 gnd! gnd! NMOS W=2.88u L=500n
M101 net10 net8 vdd! vdd! PMOS w=1u l=0.24u
M16 net13 net8 vdd! vdd! PMOS W=1.44u L=1u
M100 net8 net8 vdd! vdd! PMOS w=4u l=2.4e-7
L100 gnd! 0 1n
R100 net6 net12 1k
C100 net13 net4 2e-12
R101 net12 net4 1k
.end

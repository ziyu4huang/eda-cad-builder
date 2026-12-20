* medium_compound_034
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=480n L=500n
M100 net1 net1 vdd! vdd! NMOS w=0.35u l=0.35u
M2 net2 net3 net4 net5 PMOS W=360n L=720n
M4 net4 net8 vdd! net4 PMOS W=480n L=180n
M5 net0 net2 gnd! gnd! NMOS W=1.44u l=2.4e-7
M6 net1 net6 gnd! gnd! NMOS W=720n L=1u
M7 net2 net2 gnd! gnd! NMOS w=0.000001 L=1u
M8 net6 net6 gnd! gnd! NMOS W=1.44u L=500n
M9 net9 net9 gnd! gnd! NMOS W=3.84u l=0.0000005
M10 net8 net10 gnd! gnd! NMOS W=1.92u L=500n
M11 net10 net10 gnd! gnd! NMOS W=480n L=360n
M13 net8 net8 vdd! vdd! PMOS W=720n L=720n
M14 net10 net11 vdd! vdd! PMOS w=0.5u L=360n
M15 net11 net12 gnd! gnd! NMOS W=2.88u L=720n
M16 net12 net12 gnd! gnd! NMOS W=7.68u L=360n
M101 net11 net11 vdd! vdd! NMOS w=0.5u l=2.4e-7
M18 net12 net11 vdd! vdd! PMOS W=3.84u L=720n
R100 net12 net0 4.7k
L100 net10 net8 100n
R101 net2 net3 10k
.end

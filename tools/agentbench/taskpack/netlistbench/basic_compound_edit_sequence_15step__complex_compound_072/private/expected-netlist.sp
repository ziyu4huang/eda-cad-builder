* complex_compound_072
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_4_cr5_2_flat.sp
M0 netm netm gnd! gnd! NMOS W=3.84u L=130n
M1 net1 netm gnd! gnd! NMOS W=3.84u L=180n
M2 net2 net3 net4 gnd! NMOS W=1.92u L=360n
M3 net5 net6 net4 gnd! NMOS W=1.44u L=250n
M4 net4 net7 net5 gnd! NMOS W=2.88u L=500n
M5 netm net5 vdd! vdd! PMOS W=5.76u L=1u
M6 net1 net2 vdd! vdd! PMOS W=480n L=180n
M100 net2 net2 vdd! vdd! PMOS w=1u l=0.24u
M8 net5 net5 vdd! vdd! PMOS W=3.84u L=250n
M9 net7 net7 gnd! gnd! NMOS W=360n l=0.00000018
M102 net8 net9 gnd! gnd! PMOS w=4u l=0.18u
M101 net7 net8 vdd! vdd! NMOS w=0.8u l=2.4e-7
M13 net8 net8 vdd! net7 PMOS W=5.76u L=250n
M15 net11 net11 gnd! gnd! NMOS W=3.84u L=1u
M16 net12 net11 gnd! gnd! NMOS W=5.76u L=360n
M18 net13 net13 gnd! gnd! NMOS W=7.68u L=500n
M19 net11 net10 vdd! vdd! PMOS W=480n L=720n
M20 net10 ctrl_55e669 vdd! vdd! PMOS W=7.68u L=720n
M21 net13 net10 vdd! vdd! PMOS w=0.000004 L=180n
V100 net7 net12 DC 0.6
R100 net3 net11 4.7k
C100 net10 netm 100p
.end

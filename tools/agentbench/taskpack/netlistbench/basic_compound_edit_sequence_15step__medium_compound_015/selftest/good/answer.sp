* medium_compound_015
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr14_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.92u L=1u
M101 net2 net1 vdd! vdd! NMOS w=0.35u l=0.35u
M3 net0 net5 net3 gnd! NMOS W=5.76u L=1u
M4 net2 net6 net3 net8 NMOS W=3.84u L=720n
M5 net4 net4 gnd! gnd! NMOS W=1.44u L=180n
M7 net4 net1 net7 vdd! PMOS W=480n L=500n
M100 net1 net1 vdd! vdd! NMOS w=4u l=0.35u
M9 net8 net7 gnd! gnd! NMOS W=360n L=500n
M10 net9 net1 gnd! gnd! NMOS W=720n L=180n
M11 net8 net8 ctrl_6007d4 vdd! PMOS W=5.76u L=720n
M102 net7 net8 vdd! vdd! NMOS w=1u l=2.4e-7
R100 net2 net4 17
C100 net5 net6 2e-12
V100 net2 net7 DC 1.2
L100 net1 net8 10n
R101 net3 net4 4.7k
M103 gnd! net9 net1 0 NMOS w=4u l=2.4e-7
.end

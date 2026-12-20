* medium_compound_051
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pnmos_4_cr14_2_flat.sp
M0 net0 net1 net2 net3 PMOS W=1.44u L=360n
M1 net4 net5 net11 net3 PMOS W=2.88u L=720n
M3 net0 net7 gnd! gnd! NMOS w=0.000002 L=720n
M4 net4 net7 gnd! gnd! NMOS w=2e-6 L=180n
M5 net7 net7 gnd! gnd! NMOS W=1.92u L=360n
M105 net6 net8 gnd! gnd! NMOS w=0.8u l=0.24u
M102 net8 net8 gnd! gnd! NMOS w=8u l=2.4e-7
M103 net7 net6 vdd! vdd! PMOS w=0.35u l=0.18u
M100 net6 net6 vdd! vdd! NMOS w=0.5u l=0.5u
M10 net8 ctrl_b29bee vdd! vdd! PMOS W=960n L=130n
M11 net9 net10 gnd! gnd! NMOS W=480n L=500n
M101 net11 net10 gnd! gnd! NMOS w=1u l=0.35u
M13 net9 net9 net5 vdd! PMOS W=5.76u L=250n
M104 net10 net9 vdd! vdd! NMOS w=0.8u l=0.18u
V100 net8 gnd! DC 1.8
C100 net10 net4 0.4p
C101 net2 vdd! 2e-12
.end

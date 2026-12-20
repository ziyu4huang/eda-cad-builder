* complex_compound_080
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_cr4_2_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=480n L=360n
M1 net1 net0 gnd! gnd! NMOS W=3.84u L=250n
M3 net5 net6 net4 gnd! NMOS W=720n L=720n
M4 net4 net7 gnd! gnd! NMOS W=3.84u L=250n
M102 net0 net5 vdd! vdd! NMOS w=0.35u l=0.5u
M100 net1 net2 vdd! vdd! PMOS w=0.35u l=0.5u
M7 net2 net2 vdd! vdd! PMOS W=480n L=720n
M8 gnd! net5 vdd! vdd! PMOS W=960n L=720n
M9 net7 net7 gnd! gnd! NMOS W=2.88u L=180n
M10 net8 net9 gnd! gnd! NMOS W=3.84u L=180n
M11 net9 net3 gnd! gnd! NMOS W=960n L=1u
M13 net8 net8 vdd! vdd! PMOS W=1.44u L=1u
M14 net9 net10 vdd! vdd! PMOS W=1.44u L=130n
M15 net11 net12 net13 gnd! NMOS w=5e-7 L=250n
M16 net14 net15 net11 ctrl_acf32b NMOS W=2.88u L=1u
M17 net12 net12 net11 gnd! NMOS W=5.76u L=250n
M19 net13 net13 gnd! gnd! NMOS W=360n L=180n
M20 net10 net14 gnd! gnd! NMOS W=480n L=360n
M101 net12 net10 vdd! vdd! NMOS w=4u l=0.18u
M22 net15 net10 vdd! vdd! PMOS W=3.84u L=180n
M23 net13 net10 ctrl_077b9a vdd! PMOS W=960n L=250n
M24 net10 net10 vdd! vdd! PMOS w=0.000004 L=1u
R100 vdd! gnd! 1k
V100 net1 vdd! DC 1.2
L100 gnd! net11 100n
.end

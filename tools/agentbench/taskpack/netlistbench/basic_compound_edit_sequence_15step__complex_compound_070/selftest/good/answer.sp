* complex_compound_070
* source_path=corpus/db/complex/align_fully_differential_cascode_pmos_LG_load_biasn_cr4_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=3.84u L=500n
M1 net3 net1 net4 gnd! NMOS w=0.0000005 L=500n
M105 net4 net5 gnd! gnd! NMOS w=8u l=0.24u
M3 net2 net8 gnd! gnd! NMOS W=1.44u L=360n
M4 net6 net7 vdd! vdd! PMOS W=360n L=130n
M5 net3 net8 net6 net9 PMOS W=1.92u L=720n
M7 net11 net5 net11 gnd! NMOS W=3.84u L=130n
M8 net11 net11 gnd! gnd! NMOS W=2.88u l=5e-7
M9 net5 net1 vdd! vdd! PMOS W=480n L=720n
M104 net12 net13 net14 gnd! NMOS w=4u l=0.24u
M11 net14 net16 net12 gnd! NMOS W=960n L=360n
M102 net13 net13 net12 gnd! NMOS w=0.5u l=2.4e-7
M13 net16 net16 net15 ctrl_48bbb7 NMOS W=960n L=720n
M103 net14 net14 gnd! gnd! PMOS w=2e-6 l=0.5u
M15 net11 net15 gnd! gnd! NMOS W=3.84u L=500n
M100 net13 net11 vdd! vdd! PMOS w=8u l=0.18u
M101 net14 net11 vdd! vdd! NMOS w=0.35u l=2.4e-7
M19 net11 net11 vdd! vdd! PMOS W=5.76u L=720n
R100 net1 net6 2e4
.end

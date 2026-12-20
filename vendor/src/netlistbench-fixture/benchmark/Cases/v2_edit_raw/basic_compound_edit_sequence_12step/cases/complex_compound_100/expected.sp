* complex_compound_100
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pmos_l1_cr4_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.92u L=130n
M2 net2 net3 net4 netj PMOS W=3.84u L=360n
M3 net6 net7 net4 netj PMOS W=5.76u L=720n
M4 net4 net8 vdd! vdd! PMOS W=1.92u L=720n
M5 net0 net2 gnd! gnd! NMOS W=1.92u L=500n
M102 net1 net6 gnd! gnd! PMOS w=0.8u l=0.5u
M7 net2 net2 gnd! gnd! NMOS W=480n L=720n
M8 net6 net6 gnd! gnd! NMOS W=360n L=1u
M9 net8 net9 gnd! gnd! NMOS W=480n L=1u
M10 net9 net9 gnd! gnd! NMOS W=2.88u L=360n
M105 net8 net8 vdd! vdd! NMOS w=4u l=0.18u
M12 net9 net10 vdd! vdd! PMOS W=720n L=130n
M13 net11 net12 net13 gnd! NMOS W=7.68u L=180n
M14 net14 net15 net11 gnd! NMOS W=360n L=360n
M104 net12 net12 net11 gnd! PMOS w=2e-6 l=2.4e-7
M101 net15 net15 net14 gnd! NMOS w=0.35u l=2.4e-7
M103 net13 net13 gnd! gnd! NMOS w=1u l=2.4e-7
M18 net10 net14 gnd! gnd! NMOS w=0.0000005 L=250n
M19 net12 net10 vdd! vdd! PMOS W=1.44u L=180n
M20 net15 net10 vdd! vdd! PMOS W=3.84u L=180n
M21 net13 net10 vdd! vdd! PMOS W=3.84u L=720n
M100 net10 net10 vdd! vdd! PMOS w=8u l=0.18u
C100 net15 0 3p
L100 net4 net10 1n
R100 net11 0 1k
.end

* complex_compound_079
* source_path=corpus/db/complex/align_single_ended_cascode_LG_load_biasn_cr6_3_flat.sp
M0 net0 netg gnd! gnd! NMOS W=5.76u L=250n
M1 net2 netg gnd! gnd! NMOS W=5.76u L=720n
M2 netg net3 net0 gnd! NMOS W=960n L=1u
M3 net4 net3 net2 gnd! NMOS W=7.68u L=720n
M5 net8 net9 net7 gnd! NMOS W=2.88u L=360n
M6 netg net10 gnd! gnd! NMOS W=1.44u L=360n
M7 netg net11 net8 vdd! PMOS W=2.88u L=720n
M102 net4 net11 net5 vdd! PMOS w=0.5u l=0.24u
M9 net5 net12 vdd! vdd! PMOS W=3.84u L=500n
M101 net8 net12 vdd! vdd! NMOS w=4u l=0.35u
M11 net10 net10 net13 gnd! NMOS W=5.76u l=0.18u
M103 net13 net13 gnd! gnd! PMOS w=0.35u l=0.35u
M100 net10 net3 vdd! vdd! NMOS w=2e-6 l=0.5u
M14 net13 net14 net15 gnd! NMOS W=2.88u L=130n
M15 net14 net15 gnd! gnd! NMOS W=1.44u L=720n
M16 net15 net16 gnd! gnd! NMOS W=5.76u L=180n
M17 net16 net15 gnd! gnd! NMOS W=360n L=130n
M18 net13 net13 vdd! vdd! PMOS W=360n L=500n
M19 net14 net13 vdd! vdd! PMOS w=4u L=720n
M20 net16 net13 vdd! vdd! PMOS W=720n l=0.24u
I100 net9 net14 DC 75u
L100 net8 0 10n
M104 net4 net14 net14 gnd! NMOS w=4u l=0.35u
I101 net15 0 DC 5e-5
.end

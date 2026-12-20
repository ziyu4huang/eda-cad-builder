* complex_compound_079
* source_path=corpus/db/complex/align_single_ended_cascode_LG_load_biasn_cr6_3_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=5.76u L=250n
M1 net2 net1 gnd! gnd! NMOS W=5.76u L=720n
M2 net1 net3 net0 gnd! NMOS W=960n L=1u
M4 net5 net6 net7 gnd! NMOS W=5.76u L=180n
M6 net7 net10 gnd! gnd! NMOS W=1.44u L=360n
M7 net1 net11 net8 vdd! PMOS W=2.88u L=720n
M101 net4 net11 net5 vdd! PMOS w=8u l=0.24u
M9 net5 net12 vdd! vdd! PMOS W=3.84u L=500n
M10 net8 net12 vdd! vdd! PMOS W=2.88u L=250n
M11 net10 net10 ctrl_7a3c4c gnd! NMOS W=5.76u L=250n
M12 net13 net13 gnd! gnd! NMOS W=960n L=500n
M13 net10 net3 vdd! vdd! PMOS W=2.88u L=180n
M14 net13 net14 net15 gnd! NMOS W=2.88u L=130n
M15 net14 net15 gnd! gnd! NMOS W=1.44u L=720n
M16 net15 net16 gnd! gnd! NMOS W=5.76u L=180n
M17 gnd! net16 gnd! gnd! NMOS W=360n L=130n
M18 net13 net13 vdd! vdd! PMOS W=360n L=500n
M19 net14 net13 vdd! vdd! PMOS W=720n L=720n
M20 net16 net13 vdd! net2 PMOS W=720n L=180n
V100 net13 net4 DC 0.9
C100 net15 net6 3p
C101 net14 net13 100p
M100 net6 net1 net11 gnd! NMOS w=4u l=0.35u
I100 net14 net3 DC 75u
L100 net1 net9 47n
.end

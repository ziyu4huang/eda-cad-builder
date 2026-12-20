* complex_compound_079
* source_path=corpus/db/complex/align_single_ended_cascode_LG_load_biasn_cr6_3_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=5.76u L=250n
M1 net2 net1 gnd! gnd! NMOS W=5.76u L=720n
M2 net1 net3 net0 gnd! NMOS W=960n l=0.00000035
M3 net4 net3 net2 gnd! NMOS W=7.68u L=720n
M4 net5 net6 net7 ctrl_552789 NMOS W=5.76u L=180n
M5 net8 net9 net7 gnd! NMOS W=2.88u L=360n
M6 net7 net10 gnd! gnd! NMOS W=1.44u L=360n
M7 net1 net11 net8 vdd! PMOS W=2.88u L=720n
M8 net4 net11 net5 vdd! PMOS W=7.68u L=180n
M9 net5 net12 vdd! vdd! PMOS W=3.84u L=500n
M10 net8 net12 vdd! vdd! PMOS W=2.88u L=250n
M11 net10 net10 net13 gnd! NMOS W=5.76u L=250n
M12 net13 net13 gnd! gnd! NMOS w=0.5u L=500n
M102 net10 net3 vdd! vdd! NMOS w=1u l=0.5u
M101 net13 net14 net15 gnd! NMOS w=0.5u l=0.5u
M15 net14 net15 gnd! gnd! NMOS W=1.44u L=720n
M16 net15 net16 gnd! gnd! NMOS W=5.76u L=180n
M17 net16 net16 gnd! gnd! NMOS W=360n l=0.24u
M18 net13 net13 vdd! vdd! PMOS W=360n L=500n
M100 net14 net13 vdd! vdd! NMOS w=0.35u l=0.35u
M20 net16 net13 vdd! vdd! PMOS w=0.000004 L=180n
I100 net10 net16 DC 35u
.end

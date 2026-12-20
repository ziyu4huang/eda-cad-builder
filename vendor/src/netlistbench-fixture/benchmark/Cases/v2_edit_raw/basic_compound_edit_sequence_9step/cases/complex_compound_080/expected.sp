* complex_compound_080
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_cr4_2_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=480n l=0.00000035
M1 net1 net0 gnd! gnd! NMOS W=3.84u L=250n
M3 net5 net6 net4 gnd! NMOS W=720n L=720n
M4 net4 net7 gnd! gnd! NMOS W=3.84u L=250n
M5 net0 net5 vdd! vdd! PMOS W=2.88u L=1u
M6 net1 net2 vdd! vdd! PMOS W=480n L=250n
M7 net2 net2 vdd! vdd! PMOS W=480n L=720n
M8 net5 net5 vdd! vdd! PMOS W=960n l=0.0000005
M9 net7 net7 gnd! net9 NMOS W=2.88u L=180n
M10 net8 net9 gnd! gnd! NMOS W=3.84u L=180n
M11 net9 net9 gnd! gnd! NMOS W=960n L=1u
M12 net7 net8 vdd! vdd! PMOS W=960n L=130n
M13 net8 net8 vdd! vdd! PMOS W=1.44u L=1u
M14 net9 netw vdd! vdd! PMOS W=1.44u L=130n
M15 net11 net12 net13 gnd! NMOS w=0.0000005 L=250n
M16 net14 net15 net11 gnd! NMOS W=2.88u L=1u
M17 net12 net12 net11 gnd! NMOS W=5.76u L=250n
M18 net15 net15 net14 gnd! NMOS W=1.92u L=130n
M19 net13 net13 gnd! gnd! NMOS W=360n L=180n
M20 netw net14 gnd! gnd! NMOS W=480n L=360n
M21 net12 netw vdd! vdd! PMOS W=7.68u L=1u
M22 net15 netw vdd! vdd! PMOS W=3.84u L=180n
M23 net13 netw vdd! vdd! PMOS W=960n L=250n
M24 netw netw vdd! vdd! PMOS W=3.84u L=1u
V100 net12 net14 DC 1.8
R100 net4 0 17
I100 gnd! net1 DC 20u
.end

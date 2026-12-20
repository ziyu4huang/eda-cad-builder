* medium_compound_051
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pnmos_4_cr14_2_flat.sp
M0 net0 net1 net2 net3 PMOS w=4u L=360n
M1 net4 net5 net2 net3 PMOS W=2.88u L=720n
M2 net2 net6 vdd! vdd! PMOS W=480n l=0.5u
M100 net0 net7 gnd! gnd! NMOS w=0.35u l=0.18u
M4 net1 net7 gnd! gnd! NMOS W=1.44u L=180n
M6 net6 net8 gnd! gnd! NMOS W=7.68u L=180n
M8 net7 net6 vdd! vdd! PMOS W=2.88u L=500n
M9 net6 net6 ctrl_847f65 vdd! PMOS W=3.84u L=500n
M10 net8 net9 vdd! vdd! PMOS W=960n L=130n
M11 net9 net10 gnd! gnd! NMOS W=480n l=3.5e-7
M12 net11 net9 gnd! gnd! NMOS W=5.76u L=500n
M13 net9 net9 net3 vdd! PMOS W=5.76u L=250n
M14 net10 net9 vdd! vdd! PMOS W=480n L=360n
R100 net3 0 17
I100 net10 net6 DC 35u
.end

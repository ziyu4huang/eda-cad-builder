* medium_compound_004
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr14_2_flat.sp
M0 net0 net1 net4 vdd! PMOS W=720n L=500n
M2 net3 net6 gnd! gnd! NMOS W=2.88u L=500n
M3 net0 net5 net3 gnd! NMOS w=0.000002 L=180n
M4 net2 net6 net3 gnd! NMOS w=4e-6 L=130n
M100 net4 net4 gnd! gnd! NMOS w=4u l=0.18u
M6 vdd! net7 gnd! gnd! NMOS W=480n L=250n
M7 net7 net7 gnd! gnd! NMOS w=0.5u L=500n
M8 net4 net1 vdd! net7 PMOS W=360n L=130n
M9 net1 net1 vdd! net10 PMOS W=3.84u L=360n
M101 net7 net8 vdd! vdd! NMOS w=4u l=0.24u
M11 net8 net9 gnd! gnd! NMOS W=1.44u L=130n
M12 net10 net9 gnd! net1 NMOS W=5.76u L=500n
M13 net8 net8 vdd! vdd! PMOS W=3.84u l=2.4e-7
M14 net9 net8 vdd! ctrl_63e2e3 PMOS W=480n L=500n
C100 net0 net10 100p
.end

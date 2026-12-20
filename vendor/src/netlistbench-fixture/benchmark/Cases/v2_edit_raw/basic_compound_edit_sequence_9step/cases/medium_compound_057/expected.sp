* medium_compound_057
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_pnmos_4_cr15_1_flat.sp
M2 net3 net2 vdd! vdd! PMOS W=2.88u L=1u
M3 net4 net0 vdd! vdd! PMOS W=960n L=500n
M5 net0 net5 net6 gnd! NMOS W=3.84u L=500n
M7 net6 net8 gnd! gnd! NMOS W=720n L=1u
M8 net4 net3 gnd! gnd! NMOS W=480n L=720n
M9 net8 net8 gnd! gnd! NMOS W=1.92u l=0.35u
M10 net9 ctrl_6bd683 gnd! gnd! NMOS W=1.44u L=130n
M11 net10 net10 gnd! gnd! NMOS W=1.92u L=130n
M12 net8 net9 vdd! gnd! PMOS W=960n L=250n
M13 net9 net9 vdd! vdd! PMOS W=3.84u L=180n
M14 net10 net11 vdd! vdd! PMOS W=360n L=360n
M15 net11 net11 vdd! vdd! PMOS W=480n L=720n
L100 net11 net8 47n
I100 net2 net8 DC 35u
.end

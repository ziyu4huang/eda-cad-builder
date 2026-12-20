* complex_compound_082
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_cr16_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=5.76u L=180n
M1 net2 net3 vdd! vdd! PMOS W=720n L=1u
M2 net1 net3 vdd! vdd! PMOS W=720n L=180n
M3 netq net2 vdd! vdd! PMOS W=480n L=130n
M5 net2 net6 net7 gnd! NMOS W=2.88u L=720n
M6 net1 net8 net7 gnd! NMOS W=960n L=500n
M7 net7 net5 gnd! gnd! NMOS W=360n L=250n
M8 netq net5 gnd! gnd! NMOS W=960n L=180n
M9 net5 net5 gnd! ctrl_5e825e NMOS W=2.88u L=250n
M10 net3 net9 gnd! gnd! NMOS W=960n l=0.0000005
M11 net9 net9 gnd! gnd! NMOS W=5.76u L=500n
M12 net5 net3 vdd! vdd! PMOS W=5.76u L=250n
M13 net3 net3 vdd! vdd! PMOS W=480n L=180n
M100 net9 net10 vdd! vdd! PMOS w=0.8u l=0.24u
M15 net10 net10 net11 vdd! PMOS W=7.68u L=1u
L100 vdd! net10 1n
.end

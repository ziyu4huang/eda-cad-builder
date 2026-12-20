* complex_device_add_100
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_l1_cr6_3_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=5.76u L=180n
M1 net2 net3 vdd! vdd! PMOS W=5.76u L=360n
M2 net1 net3 vdd! vdd! PMOS W=1.44u L=1u
M3 net4 net2 vdd! vdd! PMOS W=960n L=250n
M4 net0 net5 gnd! gnd! NMOS W=720n L=500n
M5 net2 net6 net7 gnd! NMOS W=2.88u L=180n
M6 net1 net8 net7 gnd! NMOS W=1.44u L=500n
M7 net7 net5 gnd! gnd! NMOS W=480n L=720n
M8 net4 net5 gnd! gnd! NMOS W=720n L=130n
M9 net3 net5 gnd! gnd! NMOS W=720n L=1u
M10 net5 net5 gnd! gnd! NMOS W=960n L=720n
M11 net3 net3 vdd! vdd! PMOS W=3.84u L=500n
M12 net5 net9 vdd! vdd! PMOS W=7.68u L=500n
M13 net9 net10 net11 gnd! NMOS W=480n L=250n
M14 net10 net11 gnd! gnd! NMOS W=720n L=130n
M15 net11 net12 gnd! gnd! NMOS W=2.88u L=250n
M16 net12 net12 gnd! gnd! NMOS W=720n L=500n
M17 net9 net9 vdd! vdd! PMOS W=1.44u L=250n
M18 net10 net9 vdd! vdd! PMOS W=5.76u L=1u
M19 net12 net9 vdd! vdd! PMOS W=1.92u L=130n
L100 net12 net11 100n
.end

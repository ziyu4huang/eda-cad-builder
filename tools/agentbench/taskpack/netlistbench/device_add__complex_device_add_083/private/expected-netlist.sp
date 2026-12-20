* complex_device_add_083
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_cr1_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=5.76u L=180n
M1 net3 net4 net5 gnd! NMOS W=1.44u L=720n
M2 net2 net6 net7 gnd! NMOS W=2.88u L=360n
M3 net5 net8 net7 gnd! NMOS W=480n L=720n
M4 net7 net9 gnd! gnd! NMOS W=960n L=360n
M5 net0 net10 net11 vdd PMOS W=1.92u L=250n
M6 net3 net12 net13 vdd PMOS W=1.44u L=1u
M7 net11 net14 vdd! vdd! PMOS W=1.92u L=720n
M8 net13 net14 vdd! vdd! PMOS W=360n L=180n
M9 net10 net15 vdd! vdd! PMOS W=5.76u L=500n
M10 net12 net15 vdd! vdd! PMOS W=7.68u L=720n
M11 net16 net17 gnd! gnd! NMOS W=720n L=250n
M12 net10 net11 net16 gnd! NMOS W=2.88u L=180n
M13 net12 net13 net16 gnd! NMOS W=7.68u L=720n
M14 net4 net18 vdd! vdd! PMOS W=360n L=1u
M15 net1 net18 vdd! vdd! PMOS W=1.92u L=130n
M16 net19 net20 gnd! gnd! NMOS W=2.88u L=720n
M17 net4 net5 net19 gnd! NMOS W=1.92u L=250n
M18 net1 net2 net19 gnd! NMOS W=480n L=360n
M19 net14 net21 gnd! gnd! NMOS W=7.68u L=720n
M20 net14 net14 vdd! vdd! PMOS W=360n L=500n
M21 net21 net21 gnd! gnd! NMOS W=3.84u L=360n
V100 net0 net13 DC 0.9
.end

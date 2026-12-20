* medium_device_add_033
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_pnmos_cr16_1_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=7.68u L=720n
M1 net1 net0 gnd! gnd! NMOS W=720n L=500n
M2 net2 net3 net4 gnd! NMOS W=960n L=250n
M3 net5 net6 net4 gnd! NMOS W=720n L=130n
M4 net4 net7 gnd! gnd! NMOS W=5.76u L=500n
M5 net0 net5 vdd! vdd! PMOS W=1.92u L=500n
M6 net1 net2 vdd! vdd! PMOS W=2.88u L=1u
M7 net2 net2 vdd! vdd! PMOS W=1.44u L=500n
M8 net5 net5 vdd! vdd! PMOS W=360n L=500n
M9 net7 net7 gnd! gnd! NMOS W=5.76u L=720n
M10 net8 net9 gnd! gnd! NMOS W=360n L=360n
M11 net9 net9 gnd! gnd! NMOS W=1.44u L=130n
M12 net7 net8 vdd! vdd! PMOS W=480n L=720n
M13 net8 net8 vdd! vdd! PMOS W=480n L=500n
M14 net9 net10 vdd! vdd! PMOS W=5.76u L=360n
M15 net10 net10 net11 vdd! PMOS W=480n L=180n
L100 net4 net10 47n
.end

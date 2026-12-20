* medium_device_add_038
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_cr14_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=1.92u L=180n
M1 net1 net2 gnd! gnd! NMOS W=360n L=360n
M2 net2 net2 gnd! gnd! NMOS W=3.84u L=1u
M3 net0 net3 vdd! vdd! PMOS W=7.68u L=130n
M4 net4 net3 vdd! vdd! PMOS W=360n L=1u
M5 net1 net5 net4 net6 PMOS W=1.44u L=360n
M6 net2 net7 net4 net6 PMOS W=360n L=1u
M7 net8 net8 gnd! gnd! NMOS W=360n L=180n
M8 net3 net9 gnd! gnd! NMOS W=360n L=1u
M9 net9 net9 gnd! gnd! NMOS W=360n L=720n
M10 net8 net3 vdd! vdd! PMOS W=7.68u L=720n
M11 net3 net3 vdd! vdd! PMOS W=2.88u L=720n
M12 net9 net10 vdd! vdd! PMOS W=360n L=250n
M13 net10 net11 gnd! gnd! NMOS W=1.92u L=130n
M14 net12 net11 gnd! gnd! NMOS W=480n L=130n
M15 net10 net10 vdd! vdd! PMOS W=5.76u L=360n
M16 net11 net10 vdd! vdd! PMOS W=960n L=720n
V100 net9 vdd! DC 1.2
.end

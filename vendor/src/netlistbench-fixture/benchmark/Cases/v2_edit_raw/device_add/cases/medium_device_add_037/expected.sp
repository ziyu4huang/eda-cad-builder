* medium_device_add_037
* source_path=corpus/db/medium/align_single_ended_current_mirror_LG_nmos_l1_cr14_2_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=7.68u L=1u
M1 net1 net0 gnd! gnd! NMOS W=960n L=1u
M2 net2 net3 net4 gnd! NMOS W=360n L=1u
M3 net5 net6 net4 gnd! NMOS W=360n L=360n
M4 net4 net7 gnd! gnd! NMOS W=720n L=720n
M5 net0 net5 vdd! vdd! PMOS W=3.84u L=500n
M6 net1 net2 vdd! vdd! PMOS W=960n L=360n
M7 net2 net2 vdd! vdd! PMOS W=960n L=360n
M8 net5 net5 vdd! vdd! PMOS W=3.84u L=250n
M9 net7 net7 gnd! gnd! NMOS W=960n L=250n
M10 net8 net9 gnd! gnd! NMOS W=3.84u L=130n
M11 net7 net8 vdd! vdd! PMOS W=1.92u L=130n
M12 net8 net8 vdd! vdd! PMOS W=720n L=130n
M13 net10 net9 gnd! gnd! NMOS W=1.92u L=180n
M14 net11 net9 gnd! gnd! NMOS W=1.44u L=180n
M15 net10 net10 vdd! vdd! PMOS W=3.84u L=500n
M16 net9 net10 vdd! vdd! PMOS W=7.68u L=250n
L100 net3 net5 1n
.end

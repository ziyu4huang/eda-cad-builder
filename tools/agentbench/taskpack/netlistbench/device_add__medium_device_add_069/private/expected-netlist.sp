* medium_device_add_069
* source_path=corpus/db/medium/align_fully_differential_cascode_LG_load_biasp_LV_cr14_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=7.68u L=360n
M1 net3 net4 net2 gnd! NMOS W=1.44u L=720n
M2 net2 net5 gnd! gnd! NMOS W=1.92u L=360n
M3 net3 net6 net7 vdd! PMOS W=360n L=720n
M4 net0 net6 net8 vdd! PMOS W=960n L=1u
M5 net8 net9 vdd! vdd! PMOS W=3.84u L=180n
M6 net7 net9 vdd! vdd! PMOS W=960n L=250n
M7 net6 net10 gnd! gnd! NMOS W=960n L=360n
M8 net11 net6 vdd! vdd! PMOS W=1.44u L=360n
M9 net6 net6 net11 vdd! PMOS W=480n L=1u
M10 net12 net10 gnd! gnd! NMOS W=1.44u L=180n
M11 net13 net10 gnd! gnd! NMOS W=3.84u L=360n
M12 net12 net12 vdd! vdd! PMOS W=2.88u L=1u
M13 net10 net12 vdd! vdd! PMOS W=2.88u L=1u
L100 net1 net10 1n
.end

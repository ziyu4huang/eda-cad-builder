* medium_device_add_061
* source_path=corpus/db/medium/align_single_ended_pmos_LG_pmos_cr7_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=1.92u L=360n
M1 net1 net1 gnd! gnd! NMOS W=2.88u L=250n
M2 net0 net2 net3 net4 PMOS W=720n L=130n
M3 net1 net5 net3 net4 PMOS W=960n L=250n
M4 net3 net6 vdd! vdd! PMOS W=7.68u L=130n
M5 net6 net7 gnd! gnd! NMOS W=1.92u L=500n
M6 net6 net6 vdd! vdd! PMOS W=7.68u L=250n
M7 net8 net7 gnd! gnd! NMOS W=1.92u L=180n
M8 net7 net7 gnd! gnd! NMOS W=3.84u L=250n
I100 net8 net5 DC 35u
.end

* medium_device_add_031
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_LV_cr7_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=720n L=250n
M1 net3 net4 net2 gnd! NMOS W=960n L=360n
M2 net2 net5 gnd! gnd! NMOS W=720n L=250n
M3 net3 net6 net7 vdd! PMOS W=3.84u L=1u
M4 net0 net6 net8 vdd! PMOS W=3.84u L=1u
M5 net8 net3 vdd! vdd! PMOS W=1.44u L=1u
M6 net7 net3 vdd! vdd! PMOS W=360n L=180n
M7 net6 net9 gnd! gnd! NMOS W=7.68u L=360n
M8 net10 net6 vdd! vdd! PMOS W=960n L=180n
M9 net6 net6 net10 vdd! PMOS W=2.88u L=500n
M10 net11 net9 gnd! gnd! NMOS W=360n L=1u
M11 net9 net9 gnd! gnd! NMOS W=960n L=500n
M100 net8 net0 net2 gnd! NMOS w=2e-6 l=0.18u
.end

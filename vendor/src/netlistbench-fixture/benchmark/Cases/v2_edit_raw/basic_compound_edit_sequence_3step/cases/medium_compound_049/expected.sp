* medium_compound_049
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_LV_cr12_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=2.88u L=500n
M1 netq net4 net2 gnd! NMOS W=2.88u L=1u
M2 net2 net5 gnd! gnd! NMOS W=1.92u L=180n
M3 netq net6 net7 vdd! PMOS W=360n L=360n
M4 net0 net6 net8 vdd! PMOS W=480n L=500n
M5 net8 netq vdd! vdd! PMOS W=1.92u L=720n
M6 net7 netq vdd! vdd! PMOS W=960n L=180n
M7 net6 net9 gnd! gnd! NMOS W=960n L=720n
M8 net10 net6 vdd! vdd! PMOS W=5.76u L=360n
M9 net6 net6 net10 net8 PMOS W=3.84u L=360n
M10 net9 net9 gnd! gnd! NMOS W=720n L=1u
M11 net11 net9 gnd! gnd! NMOS W=960n L=1u
M12 net9 net11 vdd! vdd! PMOS W=1.92u L=360n
C100 net8 net10 3p
.end

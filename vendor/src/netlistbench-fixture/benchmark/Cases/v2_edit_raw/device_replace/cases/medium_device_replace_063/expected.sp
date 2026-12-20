* medium_device_replace_063
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_nmos_cr2_2_flat.sp
M100 net0 net1 net2 gnd! NMOS w=2e-6 l=0.18u
M1 net3 net4 net2 gnd! NMOS W=960n L=500n
M2 net2 net5 gnd! gnd! NMOS W=5.76u L=130n
M3 net3 net6 net7 vdd! PMOS W=1.44u L=250n
M4 net0 net6 net8 vdd! PMOS W=2.88u L=500n
M5 net8 net3 vdd! vdd! PMOS W=1.92u L=250n
M6 net7 net3 vdd! vdd! PMOS W=3.84u L=130n
M7 net5 net5 gnd! gnd! NMOS W=720n L=1u
M8 net5 net9 vdd! vdd! PMOS W=2.88u L=1u
M9 net9 net10 net11 gnd! NMOS W=1.92u L=250n
M10 net10 net11 gnd! gnd! NMOS W=360n L=180n
M11 net9 net9 vdd! vdd! PMOS W=480n L=360n
M12 net10 net9 vdd! vdd! PMOS W=480n L=1u
.end

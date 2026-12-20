* medium_device_replace_069
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_current_mirror_LG_nmos_cr16_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.92u L=130n
M1 net3 net4 net2 gnd! NMOS W=480n L=500n
M2 net2 net5 gnd! gnd! NMOS W=360n L=500n
M3 net3 net6 net7 vdd! PMOS W=960n L=360n
M100 net0 net6 net8 vdd! NMOS w=2e-6 l=2.4e-7
M5 net8 net3 vdd! vdd! PMOS W=480n L=500n
M6 net7 net3 vdd! vdd! PMOS W=5.76u L=250n
M7 net5 net5 gnd! gnd! NMOS W=480n L=250n
M8 net5 net9 vdd! vdd! PMOS W=360n L=130n
M9 net9 net9 net10 vdd! PMOS W=1.92u L=180n
.end

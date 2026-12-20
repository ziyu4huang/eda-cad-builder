* complex_device_add_098
* source_path=corpus/db/complex/align_single_ended_low_voltage_cascode_pmos_LG_npmos_cr4_2_flat.sp
M0 net0 net1 net2 net3 PMOS W=5.76u L=180n
M1 net4 net5 net2 net3 PMOS W=360n L=500n
M2 net2 net6 vdd! vdd! PMOS W=480n L=500n
M3 net0 net7 net8 gnd! NMOS W=1.44u L=130n
M4 net4 net7 net9 gnd! NMOS W=960n L=180n
M5 net8 net4 gnd! gnd! NMOS W=360n L=130n
M6 net9 net4 gnd! gnd! NMOS W=960n L=180n
M7 net6 net10 gnd! gnd! NMOS W=1.92u L=1u
M8 net10 net10 gnd! gnd! NMOS W=2.88u L=180n
M9 net11 net12 gnd! gnd! NMOS W=480n L=360n
M10 net6 net6 vdd! vdd! PMOS W=2.88u L=720n
M11 net10 net11 vdd! vdd! PMOS W=7.68u L=130n
M12 net11 net11 vdd! vdd! PMOS W=5.76u L=1u
M13 net13 net14 net12 gnd! NMOS W=7.68u L=1u
M14 net15 net16 net13 gnd! NMOS W=360n L=1u
M15 net14 net14 net13 gnd! NMOS W=480n L=360n
M16 net16 net16 net15 gnd! NMOS W=720n L=130n
M17 net12 net12 gnd! gnd! NMOS W=7.68u L=180n
M18 net17 net15 gnd! gnd! NMOS W=720n L=360n
M19 net14 net17 vdd! vdd! PMOS W=720n L=130n
M20 net16 net17 vdd! vdd! PMOS W=5.76u L=360n
M21 net12 net17 vdd! vdd! PMOS W=5.76u L=1u
M22 net17 net17 vdd! vdd! PMOS W=2.88u L=500n
R100 net14 net15 1k
.end

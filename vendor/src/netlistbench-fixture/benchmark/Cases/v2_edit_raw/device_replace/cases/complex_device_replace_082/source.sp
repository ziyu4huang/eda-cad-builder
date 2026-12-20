* complex_device_replace_082
* source_path=corpus/db/complex/align_single_ended_cascode_LG_load_biasn_LV_cr5_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=3.84u L=500n
M1 net2 net1 gnd! gnd! NMOS W=720n L=720n
M2 net1 net3 net0 gnd! NMOS W=360n L=720n
M3 net4 net3 net2 gnd! NMOS W=720n L=720n
M4 net5 net6 net7 gnd! NMOS W=360n L=130n
M5 net8 net9 net7 gnd! NMOS W=720n L=130n
M6 net7 net10 gnd! gnd! NMOS W=480n L=720n
M7 net1 net11 net8 vdd! PMOS W=1.44u L=130n
M8 net4 net11 net5 vdd! PMOS W=7.68u L=180n
M9 net5 net12 vdd! vdd! PMOS W=3.84u L=1u
M10 net8 net12 vdd! vdd! PMOS W=2.88u L=1u
M11 net13 net14 gnd! gnd! NMOS W=2.88u L=180n
M12 net14 net14 net13 gnd! NMOS W=1.44u L=250n
M13 net14 net3 vdd! vdd! PMOS W=5.76u L=180n
M14 net15 net15 gnd! gnd! NMOS W=1.44u L=500n
M15 net16 net15 gnd! gnd! NMOS W=360n L=500n
M16 net14 net17 net16 gnd! NMOS W=2.88u L=250n
M17 net17 net17 gnd! gnd! NMOS W=7.68u L=720n
M18 net15 net14 vdd! vdd! PMOS W=7.68u L=1u
M19 net14 net14 vdd! vdd! PMOS W=1.92u L=360n
M20 net17 net14 vdd! vdd! PMOS W=480n L=130n
.end

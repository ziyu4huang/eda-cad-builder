* medium_device_replace_035
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr2_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=1.92u L=130n
M1 net3 net1 net4 gnd! NMOS W=720n L=250n
M2 net4 net0 gnd! gnd! NMOS W=480n L=360n
M3 net2 net0 gnd! gnd! NMOS W=960n L=180n
M4 net5 net6 vdd! vdd! PMOS W=1.44u L=130n
M5 net3 net7 net5 net8 PMOS W=3.84u L=500n
M6 net0 net9 net5 net8 PMOS W=7.68u L=130n
M7 net10 net11 gnd! gnd! NMOS W=2.88u L=180n
M8 net11 net11 net10 gnd! NMOS W=960n L=500n
M9 net11 net1 vdd! vdd! PMOS W=1.44u L=500n
M10 net11 net12 net13 gnd! NMOS W=480n L=180n
M11 net12 net13 gnd! gnd! NMOS W=1.92u L=130n
M12 net11 net11 vdd! vdd! PMOS W=960n L=250n
M100 net12 net11 vdd! vdd! PMOS w=0.35u l=0.35u
.end

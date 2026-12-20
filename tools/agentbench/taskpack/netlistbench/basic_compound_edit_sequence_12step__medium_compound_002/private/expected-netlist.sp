* medium_compound_002
* source_path=corpus/db/medium/align_single_ended_LG_nmos_cr2_2_flat.sp
M102 net3 net4 net2 gnd! PMOS w=0.35u l=0.24u
M4 net3 net3 vdd! vdd! PMOS W=720n l=0.24u
M5 netn netn gnd! gnd! NMOS W=480n L=130n
M6 gnd! net6 vdd! vdd! PMOS W=480n L=180n
M7 net6 net7 net8 gnd! NMOS W=960n l=0.0000005
M8 net7 net8 gnd! net6 NMOS W=360n L=180n
M100 net6 net6 vdd! vdd! PMOS w=0.8u l=0.35u
M10 net7 ctrl_59156e vdd! vdd! PMOS W=2.88u L=180n
M101 net8 net2 net6 gnd! NMOS w=2e-6 l=0.35u
.end

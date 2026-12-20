* medium_compound_017
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr1_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=480n L=1u
M1 net1 net1 vdd! vdd! PMOS W=2.88u L=1u
M2 net2 net3 netf net5 PMOS W=1.92u L=720n
M3 net6 net7 netf net5 PMOS W=480n L=720n
M4 netf net8 vdd! vdd! PMOS W=3.84u L=130n
M5 net0 net2 gnd! gnd! NMOS W=1.44u L=180n
M6 net1 net6 gnd! gnd! NMOS W=1.44u L=130n
M7 net2 net2 gnd! gnd! NMOS W=3.84u L=720n
M8 net6 ctrl_de7081 gnd! gnd! NMOS W=360n L=720n
M9 net8 net9 gnd! gnd! NMOS w=2e-6 L=500n
M100 net8 net8 vdd! vdd! PMOS w=0.8u l=0.24u
C100 gnd! net8 100p
.end

* medium_compound_006
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr13_1_flat.sp
M0 nete net1 net2 gnd! NMOS W=7.68u L=130n
M1 net3 ctrl_202389 net4 gnd! NMOS W=480n L=720n
M2 net4 nete gnd! gnd! NMOS W=360n L=130n
M3 net2 nete gnd! gnd! NMOS W=3.84u L=1u
M4 net5 net6 vdd! vdd! PMOS W=7.68u L=130n
M5 net3 net7 net5 net8 PMOS W=960n l=0.00000018
M6 nete net9 net5 net8 PMOS W=360n L=500n
M8 net11 net11 net10 gnd! NMOS W=720n L=130n
M100 net11 net1 vdd! vdd! NMOS w=0.8u l=0.5u
M10 net11 net12 gnd! gnd! NMOS W=5.76u L=180n
M11 net12 net12 gnd! gnd! NMOS W=3.84u L=500n
M12 net11 net11 vdd! vdd! PMOS W=7.68u L=720n
M13 net12 net11 vdd! vdd! PMOS W=2.88u L=720n
V100 nete net1 DC 1.2
.end

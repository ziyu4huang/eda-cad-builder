* medium_compound_006
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr13_1_flat.sp
M0 net0 net1 net2 gnd! NMOS W=7.68u L=130n
M100 net3 net1 net4 gnd! NMOS w=0.8u l=2.4e-7
M101 net5 net6 vdd! vdd! NMOS w=8u l=0.24u
M5 net3 net7 net5 net8 PMOS W=960n L=720n
M6 net0 net9 net5 net8 PMOS W=360n l=5e-7
M8 net11 net11 net10 gnd! NMOS W=720n L=130n
M9 net11 net1 vdd! vdd! PMOS W=1.44u l=2.4e-7
M10 net11 net12 gnd! gnd! NMOS W=5.76u l=0.18u
M11 net12 net12 gnd! gnd! NMOS w=4u L=500n
M12 net11 net10 vdd! vdd! PMOS W=7.68u L=720n
M13 net12 net11 vdd! vdd! PMOS W=2.88u L=720n
L100 net3 net6 100n
R100 net10 0 17
.end

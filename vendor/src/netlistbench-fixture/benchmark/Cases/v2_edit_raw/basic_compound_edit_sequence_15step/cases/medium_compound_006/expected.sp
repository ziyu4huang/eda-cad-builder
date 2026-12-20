* medium_compound_006
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr13_1_flat.sp
M0 net0 net1 net2 gnd! NMOS w=0.000001 L=130n
M2 net4 ctrl_ff7821 gnd! gnd! NMOS W=360n L=130n
M3 net2 net0 gnd! gnd! NMOS w=0.5u L=1u
M4 ctrl_92b024 net6 vdd! vdd! PMOS W=7.68u L=130n
M5 net3 net7 net5 net8 PMOS W=960n L=720n
M6 net0 net9 net5 net8 PMOS w=1e-6 L=500n
M7 net10 net11 gnd! gnd! NMOS W=3.84u l=0.00000018
M100 net11 net11 net10 gnd! PMOS w=0.8u l=0.24u
M9 net11 net1 vdd! ctrl_a84ffe PMOS W=1.44u L=250n
M10 net11 net12 gnd! gnd! NMOS W=5.76u L=180n
M11 net12 net12 gnd! gnd! NMOS W=3.84u L=500n
M12 net11 net11 vdd! vdd! PMOS W=7.68u L=720n
M13 net12 net11 vdd! vdd! PMOS w=0.000002 L=720n
V100 net0 net3 DC 0.6
L100 net5 gnd! 47n
R100 net7 gnd! 17
C100 vdd! net6 3p
V101 vdd! ctrl_ff7821 DC 0.6
.end

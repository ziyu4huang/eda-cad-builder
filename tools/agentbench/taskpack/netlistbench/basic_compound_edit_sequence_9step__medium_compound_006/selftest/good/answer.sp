* medium_compound_006
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr13_1_flat.sp
M0 net0 net1 nett gnd! NMOS W=7.68u L=130n
M3 nett net0 gnd! gnd! NMOS W=3.84u L=1u
M4 net5 net6 vdd! vdd! PMOS W=7.68u L=130n
M5 net3 net7 net5 net8 PMOS w=0.000004 L=720n
M7 net10 net11 gnd! gnd! NMOS W=3.84u L=720n
M8 net11 net11 net10 nett NMOS W=720n L=130n
M10 net11 net12 gnd! gnd! NMOS W=5.76u L=180n
M12 net11 net11 vdd! vdd! PMOS W=7.68u L=720n
M13 net12 net11 vdd! vdd! PMOS W=2.88u L=720n
M100 nett net6 net7 vdd! PMOS w=2e-6 l=2.4e-7
.end

* medium_subckt_inline_expand_609
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr13_1.sp
.SUBCKT single_ended_telescopic_pmos Vbiasn2 Vbiasp Vinn Vinp Voutp
MM1 net14 Vbiasn2 net013 gnd! NMOS W=7.68u L=130n
MM0 Voutp Vbiasn2 net10 gnd! NMOS W=480n L=720n
MM9 net10 net14 gnd! gnd! NMOS W=360n L=130n
MM8 net013 net14 gnd! gnd! NMOS W=3.84u L=1u
MM5 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM7 Voutp Vinn net12 net19 PMOS W=960n L=720n
MM6 net14 Vinp net12 net19 PMOS W=360n L=500n
.ENDS
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=3.84u L=720n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=720n L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS
xiota LG_Vbiasn2 LG_Vbiasp Vinn Vinp Voutp single_ended_telescopic_pmos
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_inline_expand_609
* source_path=corpus/db/medium/align_single_ended_telescopic_pmos_LG_load_biasn_LV_cr13_1.sp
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
MM1_sub1 net14 LG_Vbiasn2 net013 gnd! NMOS W=7.68u L=130n
MM0_sub1 Voutp LG_Vbiasn2 net10 gnd! NMOS W=480n L=720n
MM9_sub1 net10 net14 gnd! gnd! NMOS W=360n L=130n
MM8_sub1 net013 net14 gnd! gnd! NMOS W=3.84u L=1u
MM5_sub1 net12 LG_Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM7_sub1 Voutp Vinn net12 net19 PMOS W=960n L=720n
MM6_sub1 net14 Vinp net12 net19 PMOS W=360n L=500n
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end

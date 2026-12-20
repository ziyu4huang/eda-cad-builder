* medium_subckt_inline_expand_248
* source_path=corpus/db/medium/align_single_ended_cascode_LG_load_biasn_LV_cr13_1.sp
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=360n L=250n
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=360n L=180n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=5.76u L=130n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS
MM10_sub1 net27 net12 gnd! gnd! NMOS W=1.92u L=250n
MM9_sub1 net21 net12 gnd! gnd! NMOS W=3.84u L=500n
MM8_sub1 net12 LG_Vbiasn2 net27 gnd! NMOS W=5.76u L=500n
MM7_sub1 Voutn LG_Vbiasn2 net21 gnd! NMOS W=7.68u L=360n
MM3_sub1 net32 Vinp net10 gnd! NMOS W=2.88u L=360n
MM0_sub1 net26 Vinn net10 gnd! NMOS W=5.76u L=250n
MM4_sub1 net10 LG_Vbiasn1 gnd! gnd! NMOS W=1.44u L=130n
MM6_sub1 net12 LG_Vbiasp2 net26 vdd! PMOS W=360n L=720n
MM5_sub1 Voutn LG_Vbiasp2 net32 vdd! PMOS W=7.68u L=720n
MM1_sub1 net32 LG_Vbiasp1 vdd! vdd! PMOS W=3.84u L=250n
MM2_sub1 net26 LG_Vbiasp1 vdd! vdd! PMOS W=7.68u L=500n
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end

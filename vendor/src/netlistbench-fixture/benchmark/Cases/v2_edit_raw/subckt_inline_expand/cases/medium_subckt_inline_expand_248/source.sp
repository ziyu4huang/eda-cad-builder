* medium_subckt_inline_expand_248
* source_path=corpus/db/medium/align_single_ended_cascode_LG_load_biasn_LV_cr13_1.sp
.SUBCKT single_ended_cascode Vbiasn1 Vbiasn2 Vbiasp1 Vbiasp2 Vinn Vinp Voutn
MM10 net27 net12 gnd! gnd! NMOS W=1.92u L=250n
MM9 net21 net12 gnd! gnd! NMOS W=3.84u L=500n
MM8 net12 Vbiasn2 net27 gnd! NMOS W=5.76u L=500n
MM7 Voutn Vbiasn2 net21 gnd! NMOS W=7.68u L=360n
MM3 net32 Vinp net10 gnd! NMOS W=2.88u L=360n
MM0 net26 Vinn net10 gnd! NMOS W=5.76u L=250n
MM4 net10 Vbiasn1 gnd! gnd! NMOS W=1.44u L=130n
MM6 net12 Vbiasp2 net26 vdd! PMOS W=360n L=720n
MM5 Voutn Vbiasp2 net32 vdd! PMOS W=7.68u L=720n
MM1 net32 Vbiasp1 vdd! vdd! PMOS W=3.84u L=250n
MM2 net26 Vbiasp1 vdd! vdd! PMOS W=7.68u L=500n
.ENDS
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
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn single_ended_cascode
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end

* complex_subckt_inline_expand_782
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr13_1.sp
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=5.76u L=1u
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=1.44u L=130n
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=360n L=1u
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
.ENDS
MM12_sub1 net12 LG_Vbiasp2 net37 vdd! PMOS W=960n L=720n
MM11_sub1 net23 LG_Vbiasp2 net36 vdd! PMOS W=720n L=130n
MM10_sub1 net10 LG_Vbiasp2 net35 vdd! PMOS W=720n L=500n
MM9_sub1 Voutn LG_Vbiasp2 net34 vdd! PMOS W=2.88u L=250n
MM2_sub1 net37 net12 vdd! vdd! PMOS W=5.76u L=360n
MM1_sub1 net36 net23 vdd! vdd! PMOS W=7.68u L=180n
MM6_sub1 net35 net12 vdd! vdd! PMOS W=1.44u L=720n
MM5_sub1 net34 net23 vdd! vdd! PMOS W=960n L=720n
MM14_sub1 net10 LG_Vbiasn2 net33 gnd! NMOS W=720n L=180n
MM13_sub1 Voutn LG_Vbiasn2 net31 gnd! NMOS W=1.44u L=1u
MM3_sub1 net23 Vinp net17 gnd! NMOS W=1.44u L=360n
MM0_sub1 net12 Vinn net17 gnd! NMOS W=7.68u L=360n
MM4_sub1 net17 LG_Vbiasn gnd! gnd! NMOS W=360n L=360n
MM8_sub1 net33 net10 gnd! gnd! NMOS W=3.84u L=1u
MM7_sub1 net31 net10 gnd! gnd! NMOS W=1.44u L=180n
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end

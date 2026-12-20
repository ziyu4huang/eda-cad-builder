* medium_subckt_inline_expand_087
* source_path=corpus/db/medium/align_fully_differential_cascode_pmos_LG_load_biasn_LV_cr13_1.sp
.SUBCKT LG_load_biasn_LV Vbiasn2 Biasp
MM13 net9 Vbiasn2 gnd! gnd! NMOS W=5.76u L=1u
MM15 Vbiasn2 Vbiasn2 net9 gnd! NMOS W=7.68u L=1u
MM14 Vbiasn2 Biasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
.ENDS
MM1_sub1 Voutp2 LG_Vbiasn2 net17 gnd! NMOS W=480n L=1u
MM0_sub1 Voutp1 LG_Vbiasn2 net18 gnd! NMOS W=480n L=180n
MM9_sub1 net18 LG_Vbiasn1 gnd! gnd! NMOS W=960n L=250n
MM8_sub1 net17 LG_Vbiasn1 gnd! gnd! NMOS W=2.88u L=360n
MM5_sub1 net13 LG_Vbiasp vdd! vdd! PMOS W=720n L=1u
MM7_sub1 Voutp1 Vinn net13 net20 PMOS W=7.68u L=250n
MM6_sub1 Voutp2 Vinp net13 net20 PMOS W=1.92u L=500n
xiLG_load_biasn_LV Biasp LG_Vbiasn2 LG_load_biasn_LV
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_inline_expand_095
* source_path=corpus/db/medium/align_fully_differential_cascode_pmos_LG_load_biasn_cr13_1.sp
.SUBCKT fully_differential_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp Vinn Vinp
MM1 Voutp2 Vbiasn2 net17 gnd! NMOS W=2.88u L=500n
MM0 Voutp1 Vbiasn2 net18 gnd! NMOS W=2.88u L=250n
MM9 net18 Vbiasn1 gnd! gnd! NMOS W=5.76u L=250n
MM8 net17 Vbiasn1 gnd! gnd! NMOS W=1.92u L=1u
MM5 net13 Vbiasp vdd! vdd! PMOS W=480n L=720n
MM7 Voutp1 Vinn net13 net20 PMOS W=5.76u L=360n
MM6 Voutp2 Vinp net13 net20 PMOS W=3.84u L=500n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=500n
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp Vinn Vinp fully_differential_cascode_pmos
MM15_sub1 LG_Vbiasn1 LG_Vbiasn1 Biasp gnd! NMOS W=960n L=250n
MM13_sub1 Biasp Biasp gnd! gnd! NMOS W=2.88u L=130n
MM14_sub1 LG_Vbiasn1 LG_Vbiasn2 vdd! vdd! PMOS W=7.68u L=130n
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_inline_expand_088
* source_path=corpus/db/medium/align_fully_differential_cascode_pmos_LG_load_biasn_LV_cr14_2.sp
.SUBCKT fully_differential_cascode_pmos Vbiasn1 Vbiasn2 Vbiasp Vinn Vinp
MM1 Voutp2 Vbiasn2 net17 gnd! NMOS W=1.44u L=500n
MM0 Voutp1 Vbiasn2 net18 gnd! NMOS W=2.88u L=360n
MM9 net18 Vbiasn1 gnd! gnd! NMOS W=960n L=130n
MM8 net17 Vbiasn1 gnd! gnd! NMOS W=7.68u L=360n
MM5 net13 Vbiasp vdd! vdd! PMOS W=720n L=180n
MM7 Voutp1 Vinn net13 net20 PMOS W=720n L=130n
MM6 Voutp2 Vinp net13 net20 PMOS W=1.44u L=360n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=500n
MM0 net010 Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
RR0 Vbiasn net010 1.2k
.ENDS
xiota LG_Vbiasn1 LG_Vbiasn2 LG_Vbiasp Vinn Vinp fully_differential_cascode_pmos
MM13_sub1 net9 Biasp gnd! gnd! NMOS W=2.88u L=500n
MM15_sub1 Biasp Biasp net9 gnd! NMOS W=960n L=500n
MM14_sub1 Biasp LG_Vbiasn2 vdd! vdd! PMOS W=480n L=130n
xibCR14_2 Biasn Biasp CR14_2
.end

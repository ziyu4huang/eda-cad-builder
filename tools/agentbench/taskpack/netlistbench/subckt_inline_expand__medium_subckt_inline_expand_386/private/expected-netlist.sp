* medium_subckt_inline_expand_386
* source_path=corpus/db/medium/align_single_ended_low_voltage_cascode_pmos_LG_nmos_l1_cr11_1.sp
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=720n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.44u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=500n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 680
MM1 net9 Vbiasn gnd! gnd! NMOS W=2.88u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM3 net9 net9 vdd! vdd! PMOS W=960n L=720n
MM2 Vbiasn net9 vdd! vdd! PMOS W=5.76u L=360n
.ENDS
MM7_sub1 Voutp Vinn net11 net18 PMOS W=1.44u L=130n
MM6_sub1 net13 Vinp net11 net18 PMOS W=2.88u L=720n
MM5_sub1 net11 LG_Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM1_sub1 Voutp net17 net20 gnd! NMOS W=960n L=1u
MM0_sub1 net13 net17 net19 gnd! NMOS W=1.44u L=500n
MM9_sub1 net20 net13 gnd! gnd! NMOS W=960n L=250n
MM8_sub1 net19 net13 gnd! gnd! NMOS W=7.68u L=180n
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR11_1 Biasn CR11_1
.end

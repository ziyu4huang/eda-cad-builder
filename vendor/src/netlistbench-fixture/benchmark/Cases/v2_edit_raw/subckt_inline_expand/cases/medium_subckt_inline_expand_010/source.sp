* medium_subckt_inline_expand_010
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr11_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=480n L=360n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=7.68u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=720n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=180n
.ENDS
.SUBCKT CR11_1 Vbiasn
RRF vdd! Vbiasn 820
MM1 net9 Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM3 net9 net9 vdd! vdd! PMOS W=1.44u L=1u
MM2 Vbiasn net9 vdd! vdd! PMOS W=1.44u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR11_1 Biasn CR11_1
.end

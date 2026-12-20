* medium_subckt_inline_expand_014
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr1_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM4 net14 Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM3 Voutn Vinp net14 gnd! NMOS W=720n L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=720n L=720n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=720n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=500n
.ENDS
.SUBCKT CR1_1 Vbiasn
RRF vdd! Vbiasn 180
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR1_1 Biasn CR1_1
.end

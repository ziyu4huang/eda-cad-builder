* medium_subckt_inline_expand_019
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr7_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=480n L=500n
MM4 net14 Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM3 Voutn Vinp net14 gnd! NMOS W=1.44u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=3.84u L=1u
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=500n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=250n
.ENDS
.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 82k
RR0 vdd! net7 150
RRF vdd! Vbiasn 1k
MM1 net7 Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR7_1 Biasn CR7_1
.end

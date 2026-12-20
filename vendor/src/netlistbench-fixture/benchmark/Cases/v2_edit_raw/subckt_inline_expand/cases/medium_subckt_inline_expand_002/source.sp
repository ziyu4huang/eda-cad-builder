* medium_subckt_inline_expand_002
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr14_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=1u
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=5.76u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=360n L=250n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=1u
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM0 net010 Vbiasn gnd! gnd! NMOS W=720n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=130n
RR0 Vbiasn net010 47k
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR14_2 Biasn Biasp CR14_2
.end

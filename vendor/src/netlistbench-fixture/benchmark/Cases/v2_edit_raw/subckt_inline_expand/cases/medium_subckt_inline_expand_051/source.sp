* medium_subckt_inline_expand_051
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr13_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=360n L=1u
MM4 net14 Vbiasn gnd! gnd! NMOS W=960n L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=720n L=360n
.ENDS
.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=2.88u L=360n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=5.76u L=130n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR13_2 Biasn Biasp CR13_2
.end

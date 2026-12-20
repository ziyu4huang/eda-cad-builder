* medium_subckt_inline_expand_044
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_l1_cr15_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=720n L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=7.68u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=720n L=500n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=130n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 3.3k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR15_1 Biasp CR15_1
.end

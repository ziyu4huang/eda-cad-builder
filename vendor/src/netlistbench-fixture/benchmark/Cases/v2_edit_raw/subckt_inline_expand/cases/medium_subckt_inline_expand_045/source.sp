* medium_subckt_inline_expand_045
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_l1_cr16_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=360n L=130n
MM0 Voutp Vinn net14 gnd! NMOS W=5.76u L=130n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=250n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 560
RR1 Vbiasp gnd! 330
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=360n L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR16_1 Biasp CR16_1
.end

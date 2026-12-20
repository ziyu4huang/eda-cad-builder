* medium_subckt_inline_expand_004
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr16_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=960n L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=3.84u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=720n L=180n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=130n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS
.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 270
RR1 Vbiasp gnd! 12k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=5.76u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR16_1 Biasp CR16_1
.end

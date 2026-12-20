* medium_subckt_inline_expand_003
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr15_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=480n L=720n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=130n
MM3 Voutn Vinp net14 gnd! NMOS W=360n L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=3.84u L=1u
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS
.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 560
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR15_1 Biasp CR15_1
.end

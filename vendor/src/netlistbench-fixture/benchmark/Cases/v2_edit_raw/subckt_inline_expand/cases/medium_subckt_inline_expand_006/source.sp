* medium_subckt_inline_expand_006
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr3_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=960n L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=360n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=500n
.ENDS
.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=180n
RR0 net15 gnd! 390
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR3_2 Biasn Biasp CR3_2
.end

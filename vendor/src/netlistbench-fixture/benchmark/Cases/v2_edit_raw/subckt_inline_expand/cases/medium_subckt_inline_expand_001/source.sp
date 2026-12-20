* medium_subckt_inline_expand_001
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr13_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=720n L=250n
MM3 Voutn Vinp net14 gnd! NMOS W=1.44u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=480n L=720n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.44u L=500n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=960n L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=250n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_inline_expand_127
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_cr13_1.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=960n L=360n
MM6 Voutn Vinp net12 net16 PMOS W=3.84u L=180n
MM5 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=960n L=1u
MM8 Voutn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=250n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR13_2 Biasn Biasp CR13_2
.end

* medium_subckt_inline_expand_103
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_cr13_1.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=960n L=360n
MM1 net22 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM2 net15 Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM5 Voutn net22 vdd! vdd! PMOS W=5.76u L=500n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=720n L=720n
MM3 net22 Vinp net21 gnd! NMOS W=2.88u L=720n
MM0 net15 Vinn net21 gnd! NMOS W=7.68u L=360n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM6 Voutn Vbiasn gnd! gnd! NMOS W=480n L=250n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR13_2 Biasn Biasp CR13_2
.end

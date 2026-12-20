* medium_subckt_inline_expand_008
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr5_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=360n L=720n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 Voutn Vinp net14 gnd! NMOS W=3.84u L=360n
MM0 Voutp Vinn net14 gnd! NMOS W=360n L=130n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=1u
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=5.76u L=250n
MM4 net15 net014 gnd! gnd! NMOS W=480n L=130n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=960n L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=360n
MM6 net014 Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=130n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR5_2 Biasn Biasp CR5_2
.end

* medium_subckt_inline_expand_009
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr6_3.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM3 Voutn Vinp net14 gnd! NMOS W=3.84u L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=5.76u L=1u
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=500n
.ENDS
.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=5.76u L=1u
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=2.88u L=500n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=2.88u L=180n
MM5 net15 net15 gnd! gnd! NMOS W=2.88u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=360n L=360n
MM6 net15 Vbiasp vdd! vdd! PMOS W=7.68u L=720n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

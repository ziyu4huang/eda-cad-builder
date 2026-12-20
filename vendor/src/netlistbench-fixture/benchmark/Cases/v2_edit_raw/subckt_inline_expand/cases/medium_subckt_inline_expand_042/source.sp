* medium_subckt_inline_expand_042
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_l1_cr13_1.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM4 net14 Vbiasn gnd! gnd! NMOS W=7.68u L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=480n L=180n
MM0 Voutp Vinn net14 gnd! NMOS W=2.88u L=250n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=500n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=1u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR13_2 Biasn Biasp CR13_2
.end

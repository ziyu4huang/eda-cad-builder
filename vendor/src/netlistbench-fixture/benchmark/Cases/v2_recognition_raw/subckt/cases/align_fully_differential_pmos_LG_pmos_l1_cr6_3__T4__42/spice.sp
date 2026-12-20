* ALIGN circuit fully_differential_pmos_LG_pmos_l1_cr6_3
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=1.44u L=360n
MM6 Voutn Vinp net12 net16 PMOS W=720n L=180n
MM5 net12 Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM9 Voutp Vbiasn gnd! gnd! NMOS W=960n L=180n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
.ENDS

.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=500n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=360n L=720n
.ENDS

.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=3.84u L=250n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=1.92u L=1u
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=480n L=180n
MM5 net15 net15 gnd! gnd! NMOS W=360n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=480n L=130n
MM6 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=360n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

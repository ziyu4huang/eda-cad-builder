* ALIGN circuit fully_differential_miller_compensated_LG_pnmos_cr6_3
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=360n L=1u
MM1 net22 Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM2 net15 Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM5 Voutn net22 vdd! vdd! PMOS W=2.88u L=1u
MM8 Voutp Vbiasn gnd! gnd! NMOS W=960n L=130n
MM3 net22 Vinp net21 gnd! NMOS W=360n L=720n
MM0 net15 Vinn net21 gnd! NMOS W=5.76u L=250n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.92u L=130n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS

.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=720n
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.44u L=130n
MM8 net6 net6 gnd! gnd! NMOS W=2.88u L=720n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=5.76u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM10 net6 Biasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS

.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=3.84u L=180n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=5.76u L=180n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=5.76u L=180n
MM5 net15 net15 gnd! gnd! NMOS W=5.76u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=720n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=720n L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

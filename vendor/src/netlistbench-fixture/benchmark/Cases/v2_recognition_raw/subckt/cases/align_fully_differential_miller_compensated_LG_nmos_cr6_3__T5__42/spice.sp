* ALIGN circuit fully_differential_miller_compensated_LG_nmos_cr6_3
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=960n L=720n
MM1 net22 Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM2 net15 Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM5 Voutn net22 vdd! vdd! PMOS W=1.44u L=360n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=7.68u L=720n
MM3 net22 Vinp net21 gnd! NMOS W=360n L=1u
MM0 net15 Vinn net21 gnd! NMOS W=2.88u L=360n
MM4 net21 Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=360n L=1u
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS

.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS

.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=2.88u L=500n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=2.88u L=250n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=1.92u L=180n
MM5 net15 net15 gnd! gnd! NMOS W=720n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=130n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM6 net15 Vbiasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

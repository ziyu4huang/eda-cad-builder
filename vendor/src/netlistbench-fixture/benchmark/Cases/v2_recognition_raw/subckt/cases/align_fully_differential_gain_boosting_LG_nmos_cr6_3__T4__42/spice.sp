* ALIGN circuit fully_differential_gain_boosting_LG_nmos_cr6_3
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=960n L=250n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM3 Voutn Vinp net14 gnd! NMOS W=360n L=500n
MM0 Voutp Vinn net14 gnd! NMOS W=960n L=250n
.ENDS

.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=1.92u L=500n
MM7 Voutp net19 net21 gnd! NMOS W=960n L=180n
MM3 net23 Vinp net15 gnd! NMOS W=960n L=1u
MM0 net21 Vinn net15 gnd! NMOS W=1.44u L=250n
MM4 net15 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM6 Voutn net24 net25 vdd PMOS W=720n L=130n
MM5 Voutp net20 net12 vdd PMOS W=7.68u L=180n
MM1 net25 Vbiasp vdd! vdd! PMOS W=960n L=130n
MM2 net12 Vbiasp vdd! vdd! PMOS W=3.84u L=180n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS

.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=130n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS

.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=480n L=500n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=3.84u L=500n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=360n L=1u
MM5 net15 net15 gnd! gnd! NMOS W=3.84u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=180n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=720n L=500n
MM6 net15 Vbiasp vdd! vdd! PMOS W=360n L=360n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

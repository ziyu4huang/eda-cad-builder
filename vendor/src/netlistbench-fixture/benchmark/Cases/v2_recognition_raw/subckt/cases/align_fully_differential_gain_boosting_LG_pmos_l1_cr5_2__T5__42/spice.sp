* ALIGN circuit fully_differential_gain_boosting_LG_pmos_l1_cr5_2
.SUBCKT fully_differential Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=2.88u L=500n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=250n
MM3 Voutn Vinp net14 gnd! NMOS W=360n L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=5.76u L=720n
.ENDS

.SUBCKT fully_differential_gain_boosting Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM8 Voutn net22 net23 gnd! NMOS W=720n L=250n
MM7 Voutp net19 net21 gnd! NMOS W=7.68u L=720n
MM3 net23 Vinp net15 gnd! NMOS W=7.68u L=360n
MM0 net21 Vinn net15 gnd! NMOS W=720n L=500n
MM4 net15 Vbiasn gnd! gnd! NMOS W=960n L=360n
MM6 Voutn net24 net25 vdd PMOS W=720n L=720n
MM5 Voutp net20 net12 vdd PMOS W=3.84u L=180n
MM1 net25 Vbiasp vdd! vdd! PMOS W=720n L=1u
MM2 net12 Vbiasp vdd! vdd! PMOS W=5.76u L=250n
XI3 net12 net25 net24 net20 / fully_differential
XI1 net23 net21 net19 net22 / fully_differential
.ENDS

.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.44u L=180n
.ENDS

.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=1.44u L=250n
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=7.68u L=130n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=360n
MM6 net014 Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_gain_boosting
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR5_2 Biasn Biasp CR5_2
.end

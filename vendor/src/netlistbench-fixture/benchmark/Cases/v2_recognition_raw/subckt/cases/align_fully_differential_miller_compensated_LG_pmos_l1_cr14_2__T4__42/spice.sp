* ALIGN circuit fully_differential_miller_compensated_LG_pmos_l1_cr14_2
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=960n L=360n
MM1 net22 Vbiasp vdd! vdd! PMOS W=960n L=500n
MM2 net15 Vbiasp vdd! vdd! PMOS W=960n L=360n
MM5 Voutn net22 vdd! vdd! PMOS W=720n L=180n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=480n L=720n
MM3 net22 Vinp net21 gnd! NMOS W=1.92u L=500n
MM0 net15 Vinn net21 gnd! NMOS W=2.88u L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=960n L=500n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=960n L=180n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS

.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=360n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS

.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM0 net010 Vbiasn gnd! gnd! NMOS W=480n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
RR0 Vbiasn net010 180
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR14_2 Biasn Biasp CR14_2
.end

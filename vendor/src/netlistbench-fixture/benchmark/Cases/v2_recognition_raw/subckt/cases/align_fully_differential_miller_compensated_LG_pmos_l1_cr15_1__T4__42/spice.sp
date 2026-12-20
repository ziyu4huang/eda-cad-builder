* ALIGN circuit fully_differential_miller_compensated_LG_pmos_l1_cr15_1
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=1.44u L=1u
MM1 net22 Vbiasp vdd! vdd! PMOS W=720n L=130n
MM2 net15 Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM5 Voutn net22 vdd! vdd! PMOS W=2.88u L=250n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM3 net22 Vinp net21 gnd! NMOS W=720n L=360n
MM0 net15 Vinn net21 gnd! NMOS W=2.88u L=720n
MM4 net21 Vbiasn gnd! gnd! NMOS W=360n L=360n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
.ENDS

.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS

.SUBCKT CR15_1 Vbiasp
RR1 Vbiasp gnd! 47k
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR15_1 Biasp CR15_1
.end

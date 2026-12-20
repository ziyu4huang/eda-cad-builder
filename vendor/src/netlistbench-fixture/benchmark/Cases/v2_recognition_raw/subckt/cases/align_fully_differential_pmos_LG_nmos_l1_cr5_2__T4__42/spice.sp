* ALIGN circuit fully_differential_pmos_LG_nmos_l1_cr5_2
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=1.92u L=720n
MM6 Voutn Vinp net12 net16 PMOS W=960n L=500n
MM5 net12 Vbiasp vdd! vdd! PMOS W=360n L=180n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=720n L=250n
.ENDS

.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM10 Vbiasp Biasn gnd! gnd! NMOS W=360n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=500n
.ENDS

.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=1.44u L=130n
MM4 net15 net014 gnd! gnd! NMOS W=720n L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.44u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
MM6 net014 Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=500n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end

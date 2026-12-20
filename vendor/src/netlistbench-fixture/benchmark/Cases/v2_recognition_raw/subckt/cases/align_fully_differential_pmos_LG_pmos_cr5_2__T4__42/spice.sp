* ALIGN circuit fully_differential_pmos_LG_pmos_cr5_2
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=2.88u L=720n
MM6 Voutn Vinp net12 net16 PMOS W=360n L=1u
MM5 net12 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=360n L=130n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
.ENDS

.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=960n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=180n
.ENDS

.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=3.84u L=1u
MM4 net15 net014 gnd! gnd! NMOS W=1.44u L=720n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=7.68u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=250n
MM6 net014 Vbiasp vdd! vdd! PMOS W=360n L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=1u
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR5_2 Biasn Vbiasp CR5_2
.end

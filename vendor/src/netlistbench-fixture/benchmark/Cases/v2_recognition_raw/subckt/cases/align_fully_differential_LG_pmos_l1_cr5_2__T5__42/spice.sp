* ALIGN circuit fully_differential_LG_pmos_l1_cr5_2
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM4 net14 Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM3 Voutn Vinp net14 gnd! NMOS W=1.92u L=720n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=500n
.ENDS

.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=1.44u L=720n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=1u
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=720n L=360n
.ENDS

.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=5.76u L=500n
MM4 net15 net014 gnd! gnd! NMOS W=480n L=360n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=5.76u L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM6 net014 Vbiasp vdd! vdd! PMOS W=360n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR5_2 Biasn Biasp CR5_2
.end

* ALIGN circuit single_ended_pmos_LG_pmos_l1_cr13_1
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=5.76u L=720n
MM8 net12 net12 gnd! gnd! NMOS W=1.92u L=130n
MM7 Voutp Vinn net10 net14 PMOS W=480n L=1u
MM6 net12 Vinp net10 net14 PMOS W=1.44u L=720n
MM5 net10 Vbiasp vdd! vdd! PMOS W=1.92u L=180n
.ENDS

.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM0 Vbiasp Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=5.76u L=180n
.ENDS

.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=250n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=720n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR13_2 Biasn Biasp CR13_2
.end

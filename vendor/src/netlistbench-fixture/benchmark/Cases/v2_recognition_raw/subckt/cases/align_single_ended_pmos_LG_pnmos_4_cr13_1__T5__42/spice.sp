* ALIGN circuit single_ended_pmos_LG_pnmos_4_cr13_1
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=7.68u L=180n
MM8 net12 net12 gnd! gnd! NMOS W=1.44u L=360n
MM7 Voutp Vinn net10 net14 PMOS W=5.76u L=720n
MM6 net12 Vinp net10 net14 PMOS W=1.92u L=500n
MM5 net10 Vbiasp vdd! vdd! PMOS W=720n L=250n
.ENDS

.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=500n
MM8 net6 net6 gnd! gnd! NMOS W=5.76u L=1u
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM10 net6 Biasp vdd! vdd! PMOS W=3.84u L=1u
.ENDS

.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=1u
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR13_2 Biasn Biasp CR13_2
.end

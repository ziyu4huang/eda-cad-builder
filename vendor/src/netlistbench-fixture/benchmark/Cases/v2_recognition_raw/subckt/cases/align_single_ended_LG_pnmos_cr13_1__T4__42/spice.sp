* ALIGN circuit single_ended_LG_pnmos_cr13_1
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=7.68u L=250n
MM0 Vbiasp Vinn net16 gnd! NMOS W=7.68u L=500n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
.ENDS

.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM0 Vbiasp net6 gnd! gnd! NMOS W=5.76u L=720n
MM8 net6 net6 gnd! gnd! NMOS W=720n L=500n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=250n
.ENDS

.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=480n L=1u
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=250n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=180n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR13_2 Biasn Biasp CR13_2
.end

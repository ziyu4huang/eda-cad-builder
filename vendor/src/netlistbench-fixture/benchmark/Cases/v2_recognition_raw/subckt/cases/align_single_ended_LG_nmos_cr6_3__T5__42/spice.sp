* ALIGN circuit single_ended_LG_nmos_cr6_3
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=1.44u L=180n
MM0 Vbiasp Vinn net16 gnd! NMOS W=480n L=1u
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=720n
.ENDS

.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=720n L=360n
.ENDS

.SUBCKT CR6_3 Vbiasn1 Vbiasn2 Vbiasp
MM2 Vbiasp Vbiasn2 Vbiasn1 gnd! NMOS W=2.88u L=250n
MM0 Vbiasn2 Vbiasn1 gnd! gnd! NMOS W=7.68u L=720n
MM4 Vbiasn1 net15 gnd! gnd! NMOS W=480n L=360n
MM5 net15 net15 gnd! gnd! NMOS W=3.84u L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM1 Vbiasn2 Vbiasp vdd! vdd! PMOS W=5.76u L=250n
MM6 net15 Vbiasp vdd! vdd! PMOS W=1.44u L=720n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR6_3 Biasn1 Biasn2 Biasp CR6_3
.end

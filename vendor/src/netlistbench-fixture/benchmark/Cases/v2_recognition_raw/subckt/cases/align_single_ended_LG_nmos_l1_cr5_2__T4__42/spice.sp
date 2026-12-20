* ALIGN circuit single_ended_LG_nmos_l1_cr5_2
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=5.76u L=250n
MM0 Vbiasp Vinn net16 gnd! NMOS W=960n L=1u
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=130n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=5.76u L=720n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=130n
.ENDS

.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=720n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=130n
.ENDS

.SUBCKT CR5_2 Vbiasn Vbiasp
MM5 net014 net014 gnd! gnd! NMOS W=1.44u L=360n
MM4 net15 net014 gnd! gnd! NMOS W=1.92u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=480n L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=720n
MM6 net014 Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=250n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR5_2 Biasn Vbiasp CR5_2
.end

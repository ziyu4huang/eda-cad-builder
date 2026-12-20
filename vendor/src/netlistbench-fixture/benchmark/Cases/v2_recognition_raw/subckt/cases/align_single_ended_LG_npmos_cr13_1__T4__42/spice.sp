* ALIGN circuit single_ended_LG_npmos_cr13_1
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=720n L=250n
MM0 Vbiasp Vinn net16 gnd! NMOS W=960n L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=1.44u L=250n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=500n
.ENDS

.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM10 neta Biasn gnd! gnd! NMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=1u
MM1 Vbiasn neta vdd! vdd! PMOS W=3.84u L=720n
MM0 neta neta vdd! vdd! PMOS W=1.44u L=500n
.ENDS

.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=720n L=180n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR13_2 Biasn Vbiasp CR13_2
.end

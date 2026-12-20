* ALIGN circuit single_ended_LG_nmos_cr4_2
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=960n L=250n
MM0 Vbiasp Vinn net16 gnd! NMOS W=720n L=180n
MM4 net16 Vbiasn gnd! gnd! NMOS W=720n L=360n
MM1 Voutp Vbiasp vdd! vdd! PMOS W=720n L=720n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
.ENDS

.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=1u
.ENDS

.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=480n L=250n
MM8 net025 net010 net023 gnd! NMOS W=360n L=1u
MM9 net024 net024 net023 gnd! NMOS W=7.68u L=1u
MM7 net010 net010 net025 gnd! NMOS W=360n L=500n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM0 Vbiasp net025 gnd! gnd! NMOS W=7.68u L=180n
MM10 net024 Vbiasp vdd! vdd! PMOS W=3.84u L=1u
MM4 net010 Vbiasp vdd! vdd! PMOS W=7.68u L=500n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR4_2 Biasn Biasp CR4_2
.end

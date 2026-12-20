* ALIGN circuit single_ended_pmos_LG_npmos_cr4_2
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=5.76u L=720n
MM8 net12 net12 gnd! gnd! NMOS W=360n L=500n
MM7 Voutp Vinn net10 net14 PMOS W=960n L=130n
MM6 net12 Vinp net10 net14 PMOS W=720n L=180n
MM5 net10 Vbiasp vdd! vdd! PMOS W=1.44u L=1u
.ENDS

.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=360n L=130n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=180n
MM10 neta Biasn gnd! gnd! NMOS W=720n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=130n
MM1 Vbiasn neta vdd! vdd! PMOS W=1.44u L=720n
MM0 neta neta vdd! vdd! PMOS W=480n L=360n
.ENDS

.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=2.88u L=500n
MM8 net025 net010 net023 gnd! NMOS W=7.68u L=360n
MM9 net024 net024 net023 gnd! NMOS W=720n L=130n
MM7 net010 net010 net025 gnd! NMOS W=720n L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=960n L=1u
MM10 net024 Vbiasp vdd! vdd! PMOS W=1.92u L=250n
MM4 net010 Vbiasp vdd! vdd! PMOS W=960n L=250n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=130n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=720n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR4_2 Biasn Vbiasp CR4_2
.end

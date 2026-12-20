* ALIGN circuit single_ended_pmos_LG_npmos_cr14_2
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=720n L=250n
MM8 net12 net12 gnd! gnd! NMOS W=5.76u L=250n
MM7 Voutp Vinn net10 net14 PMOS W=720n L=130n
MM6 net12 Vinp net10 net14 PMOS W=2.88u L=720n
MM5 net10 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS

.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=5.76u L=180n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM10 neta Biasn gnd! gnd! NMOS W=1.92u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM1 Vbiasn neta vdd! vdd! PMOS W=1.92u L=250n
MM0 neta neta vdd! vdd! PMOS W=1.44u L=720n
.ENDS

.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=180n
MM0 net010 Vbiasn gnd! gnd! NMOS W=1.92u L=360n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=1u
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=180n
RR0 Vbiasn net010 820
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR14_2 Biasn Vbiasp CR14_2
.end

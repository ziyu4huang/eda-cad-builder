* ALIGN circuit single_ended_pmos_LG_pnmos_4_cr16_1
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=5.76u L=180n
MM8 net12 net12 gnd! gnd! NMOS W=1.92u L=720n
MM7 Voutp Vinn net10 net14 PMOS W=3.84u L=720n
MM6 net12 Vinp net10 net14 PMOS W=960n L=500n
MM5 net10 Vbiasp vdd! vdd! PMOS W=5.76u L=180n
.ENDS

.SUBCKT LG_pnmos_4 Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=1u
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.44u L=720n
MM8 net6 net6 gnd! gnd! NMOS W=360n L=180n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=1.44u L=130n
.ENDS

.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 10k
RR1 Vbiasp gnd! 33k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=5.76u L=720n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pnmos_4 Biasp LG_Vbiasn LG_Vbiasp LG_pnmos_4
xibCR16_1 Biasp CR16_1
.end

* ALIGN circuit single_ended_pmos_LG_nmos_l1_cr7_1
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=1.92u L=180n
MM8 net12 net12 gnd! gnd! NMOS W=2.88u L=130n
MM7 Voutp Vinn net10 net14 PMOS W=5.76u L=1u
MM6 net12 Vinp net10 net14 PMOS W=5.76u L=1u
MM5 net10 Vbiasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS

.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.92u L=130n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=720n L=250n
.ENDS

.SUBCKT CR7_1 Vbiasn
RR1 Vbiasn net7 1k
RR0 vdd! net7 68k
RRF vdd! Vbiasn 220
MM1 net7 Vbiasn gnd! gnd! NMOS W=360n L=720n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR7_1 Biasn CR7_1
.end

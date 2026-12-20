* ALIGN circuit single_ended_pmos_LG_pmos_cr1_1
.SUBCKT single_ended_pmos Vbiasp Vinn Vinp Voutp
MM9 Voutp net12 gnd! gnd! NMOS W=360n L=360n
MM8 net12 net12 gnd! gnd! NMOS W=720n L=360n
MM7 Voutp Vinn net10 net14 PMOS W=480n L=130n
MM6 net12 Vinp net10 net14 PMOS W=5.76u L=250n
MM5 net10 Vbiasp vdd! vdd! PMOS W=360n L=130n
.ENDS

.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=480n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=250n
.ENDS

.SUBCKT CR1_1 Vbiasn
RRF vdd! Vbiasn 22k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
.ENDS

xiota LG_Vbiasp Vinn Vinp Voutp single_ended_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR1_1 Biasn CR1_1
.end

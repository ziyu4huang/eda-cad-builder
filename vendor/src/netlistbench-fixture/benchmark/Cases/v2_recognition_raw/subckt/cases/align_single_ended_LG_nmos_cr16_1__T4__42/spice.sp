* ALIGN circuit single_ended_LG_nmos_cr16_1
.SUBCKT single_ended Vbiasn Vinn Vinp Voutp
MM3 Voutp Vinp net16 gnd! NMOS W=7.68u L=250n
MM0 Vbiasp Vinn net16 gnd! NMOS W=960n L=250n
MM4 net16 Vbiasn gnd! gnd! NMOS W=360n L=1u
MM1 Voutp Vbiasp vdd! vdd! PMOS W=5.76u L=360n
MM2 Vbiasp Vbiasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS

.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=5.76u L=720n
.ENDS

.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 220
RR1 Vbiasp gnd! 560
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=2.88u L=130n
.ENDS

xiota LG_Vbiasn Vinn Vinp Voutp single_ended
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR16_1 Biasp CR16_1
.end

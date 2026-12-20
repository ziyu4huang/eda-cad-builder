* ALIGN circuit fully_differential_LG_pnmos_cr16_1
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=720n L=360n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=180n
MM4 net14 Vbiasn gnd! gnd! NMOS W=480n L=1u
MM3 Voutn Vinp net14 gnd! NMOS W=1.44u L=1u
MM0 Voutp Vinn net14 gnd! NMOS W=960n L=720n
.ENDS

.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM0 Vbiasp net6 gnd! gnd! NMOS W=1.44u L=360n
MM8 net6 net6 gnd! gnd! NMOS W=960n L=130n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=360n L=500n
.ENDS

.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 470
RR1 Vbiasp gnd! 2.2k
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=1.92u L=720n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR16_1 Biasp CR16_1
.end

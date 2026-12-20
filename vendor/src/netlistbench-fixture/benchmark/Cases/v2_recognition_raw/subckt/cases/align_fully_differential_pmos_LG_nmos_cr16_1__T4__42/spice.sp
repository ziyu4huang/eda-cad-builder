* ALIGN circuit fully_differential_pmos_LG_nmos_cr16_1
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=360n L=250n
MM6 Voutn Vinp net12 net16 PMOS W=1.44u L=130n
MM5 net12 Vbiasp vdd! vdd! PMOS W=360n L=720n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=1.44u L=180n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=1.92u L=360n
.ENDS

.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=2.88u L=720n
.ENDS

.SUBCKT CR16_1 Vbiasp
RR0 vdd! net6 120
RR1 Vbiasp gnd! 820
MM2 Vbiasp Vbiasp net6 vdd! PMOS W=3.84u L=500n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR16_1 Biasp CR16_1
.end

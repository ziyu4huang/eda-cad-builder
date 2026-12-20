* ALIGN circuit fully_differential_pmos_LG_nmos_l1_cr9_1
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=1.92u L=1u
MM6 Voutn Vinp net12 net16 PMOS W=720n L=360n
MM5 net12 Vbiasp vdd! vdd! PMOS W=360n L=180n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=720n L=720n
.ENDS

.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=180n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=2.88u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=360n L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=3.84u L=250n
.ENDS

.SUBCKT CR9_1 Vbiasn
RR1 net05 gnd! 27k
RRF vdd! Vbiasn 1k
MM0 Vbiasn Vbiasn net05 gnd! NMOS W=5.76u L=1u
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR9_1 Biasn CR9_1
.end

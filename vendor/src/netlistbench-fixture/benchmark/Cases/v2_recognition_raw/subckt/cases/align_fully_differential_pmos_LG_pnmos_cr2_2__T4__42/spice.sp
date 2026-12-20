* ALIGN circuit fully_differential_pmos_LG_pnmos_cr2_2
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=720n L=180n
MM6 Voutn Vinp net12 net16 PMOS W=5.76u L=130n
MM5 net12 Vbiasp vdd! vdd! PMOS W=480n L=720n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=720n L=360n
.ENDS

.SUBCKT LG_pnmos Biasp Vbiasn Vbiasp
MM1 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=180n
MM0 Vbiasp net6 gnd! gnd! NMOS W=480n L=250n
MM8 net6 net6 gnd! gnd! NMOS W=7.68u L=250n
MM2 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=720n
MM10 net6 Biasp vdd! vdd! PMOS W=2.88u L=250n
.ENDS

.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 27k
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=360n L=130n
MM0 net12 Vbiasn gnd! gnd! NMOS W=720n L=500n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=7.68u L=180n
MM1 net12 Vbiasp vdd! vdd! PMOS W=960n L=1u
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pnmos Biasp LG_Vbiasn LG_Vbiasp LG_pnmos
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end

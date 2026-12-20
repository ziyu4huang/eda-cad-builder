* ALIGN circuit fully_differential_pmos_LG_nmos_cr3_2
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=2.88u L=720n
MM6 Voutn Vinp net12 net16 PMOS W=480n L=130n
MM5 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM9 Voutp Vbiasn gnd! gnd! NMOS W=720n L=720n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=480n L=1u
.ENDS

.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=480n L=250n
.ENDS

.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=130n
RR0 net15 gnd! 10k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=180n
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=130n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR3_2 Biasn Biasp CR3_2
.end

* ALIGN circuit fully_differential_pmos_LG_nmos_l1_cr12_1
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=360n L=360n
MM6 Voutn Vinp net12 net16 PMOS W=2.88u L=130n
MM5 net12 Vbiasp vdd! vdd! PMOS W=5.76u L=130n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=1.92u L=720n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=1.44u L=360n
.ENDS

.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.92u L=500n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=3.84u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=3.84u L=360n
MM0 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=500n
.ENDS

.SUBCKT CR12_1 Vbiasn
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=960n L=720n
MM1 net10 Vbiasn gnd! gnd! NMOS W=720n L=1u
MM2 Vbiasn net10 vdd! vdd! PMOS W=480n L=180n
RRF vdd! Vbiasn 100
RR0 vdd! net10 27k
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR12_1 Biasn CR12_1
.end

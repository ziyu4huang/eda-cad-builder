* ALIGN circuit fully_differential_pmos_LG_npmos_cr3_2
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=960n L=720n
MM6 Voutn Vinp net12 net16 PMOS W=3.84u L=1u
MM5 net12 Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=720n L=1u
.ENDS

.SUBCKT LG_npmos Biasn Vbiasn Vbiasp
MM4 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=250n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=250n
MM10 neta Biasn gnd! gnd! NMOS W=480n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=960n L=720n
MM1 Vbiasn neta vdd! vdd! PMOS W=360n L=180n
MM0 neta neta vdd! vdd! PMOS W=720n L=500n
.ENDS

.SUBCKT CR3_2 Vbiasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=2.88u L=360n
RR0 net15 gnd! 22k
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=2.88u L=130n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_npmos Biasn LG_Vbiasn LG_Vbiasp LG_npmos
xibCR3_2 Biasn Vbiasp CR3_2
.end

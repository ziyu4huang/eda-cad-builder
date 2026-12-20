* ALIGN circuit fully_differential_pmos_LG_nmos_cr4_2
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 net16 PMOS W=2.88u L=130n
MM6 Voutn Vinp net12 net16 PMOS W=5.76u L=180n
MM5 net12 Vbiasp vdd! vdd! PMOS W=720n L=720n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=2.88u L=180n
MM8 Voutn Vbiasn gnd! gnd! NMOS W=3.84u L=130n
.ENDS

.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=2.88u L=250n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=1.92u L=1u
.ENDS

.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=7.68u L=180n
MM8 net025 net010 net023 gnd! NMOS W=1.92u L=360n
MM9 net024 net024 net023 gnd! NMOS W=360n L=250n
MM7 net010 net010 net025 gnd! NMOS W=720n L=720n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=3.84u L=250n
MM0 Vbiasp net025 gnd! gnd! NMOS W=480n L=500n
MM10 net024 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM4 net010 Vbiasp vdd! vdd! PMOS W=1.92u L=1u
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=960n L=180n
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=250n
.ENDS

xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR4_2 Biasn Biasp CR4_2
.end

* ALIGN circuit fully_differential_cascode_LG_load_biasp_cr4_2
.SUBCKT fully_differential_cascode Vbiasn Vbiasp1 Vbiasp2 Vinn Vinp Voutn Voutp
MM3 Voutn Vinp net16 gnd! NMOS W=5.76u L=360n
MM0 Voutp Vinn net16 gnd! NMOS W=720n L=130n
MM4 net16 Vbiasn gnd! gnd! NMOS W=480n L=720n
MM6 Voutp Vbiasp2 net22 vdd! PMOS W=480n L=1u
MM5 Voutn Vbiasp2 net21 vdd! PMOS W=720n L=180n
MM1 net21 Vbiasp1 vdd! vdd! PMOS W=7.68u L=130n
MM2 net22 Vbiasp1 vdd! vdd! PMOS W=5.76u L=250n
.ENDS

.SUBCKT LG_load_biasp Biasn Vbiasp1 Vbiasp2
MM0 Vbiasp2 Biasn gnd! gnd! NMOS W=1.92u L=1u
MM1 Vbiasp2 Vbiasp2 Vbiasp1 vdd! PMOS W=480n L=360n
MM3 Vbiasp1 Vbiasp1 vdd! vdd! PMOS W=1.44u L=1u
.ENDS

.SUBCKT CR4_2 Vbiasn Vbiasp
MM11 net023 net024 Vbiasn gnd! NMOS W=2.88u L=1u
MM8 net025 net010 net023 gnd! NMOS W=2.88u L=130n
MM9 net024 net024 net023 gnd! NMOS W=5.76u L=500n
MM7 net010 net010 net025 gnd! NMOS W=2.88u L=360n
MM2 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=360n
MM0 Vbiasp net025 gnd! gnd! NMOS W=3.84u L=250n
MM10 net024 Vbiasp vdd! vdd! PMOS W=2.88u L=1u
MM4 net010 Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM3 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=1u
MM1 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=1u
.ENDS

xiota LG_Vbiasn LG_Vbiasp1 LG_Vbiasp2 Vinn Vinp Voutn Voutp fully_differential_cascode
xiLG_load_biasp Biasn LG_Vbiasp1 LG_Vbiasp2 LG_load_biasp
xibCR4_2 Biasn Vbiasp CR4_2
.end
